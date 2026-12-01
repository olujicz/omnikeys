/// Reads the returned settings table from Luau tokens; see `LuauSettingsReader`.
struct LuauParser {
    private let text: String
    private let tokens: [LuauToken]
    private var position = 0

    init(_ text: String) throws {
        self.text = text
        var lexer = LuauLexer(text)
        tokens = try lexer.tokens()
    }

    private func error(_ message: String, at index: Int? = nil) -> LuauSettingsReader.ParseError {
        let token = tokens.indices.contains(index ?? position) ? tokens[index ?? position] : tokens.last
        return .init(message: message, line: token?.line ?? 1)
    }

    private func isSymbol(_ symbol: String, at index: Int) -> Bool {
        tokens.indices.contains(index) && tokens[index].kind == .symbol(symbol)
    }

    private func isName(_ name: String, at index: Int) -> Bool {
        tokens.indices.contains(index) && tokens[index].kind == .name(name)
    }

    /// Finds the chunk's final `return` and reads the table it returns: either `return { … }` or
    /// `return name` where `local name[: Type] = { … }` (or `name = { … }`) comes earlier.
    mutating func returnedTable() throws -> LuauTable {
        guard let returnIndex = tokens.lastIndex(where: { $0.kind == .name("return") }) else {
            throw error("settings.luau doesn't return a table")
        }
        if isSymbol("{", at: returnIndex + 1) {
            position = returnIndex + 1
            return try table()
        }
        guard tokens.indices.contains(returnIndex + 1), case let .name(variable) = tokens[returnIndex + 1].kind else {
            throw error("settings.luau returns something other than a table", at: returnIndex)
        }
        // The last assignment to `variable` before the return wins.
        for index in stride(from: returnIndex - 1, through: 0, by: -1) where isName(variable, at: index) {
            var cursor = index + 1
            if isSymbol(":", at: cursor) {
                cursor = skipTypeAnnotation(from: cursor + 1)
            }
            guard isSymbol("=", at: cursor), isSymbol("{", at: cursor + 1) else { continue }
            position = cursor + 1
            return try table()
        }
        throw error("settings.luau builds its settings table in code that OmniKeys can't read", at: returnIndex)
    }

    /// Skips a type such as `OmniWMSettings` or `{ [string]: any }` up to the `=` that follows it.
    private func skipTypeAnnotation(from start: Int) -> Int {
        var depth = 0
        var cursor = start
        while tokens.indices.contains(cursor) {
            if case let .symbol(symbol) = tokens[cursor].kind {
                if symbol == "{" || symbol == "(" || symbol == "[" {
                    depth += 1
                } else if symbol == "}" || symbol == ")" || symbol == "]" {
                    depth -= 1
                } else if symbol == "=", depth == 0 {
                    return cursor
                }
            }
            cursor += 1
        }
        return cursor
    }

    private mutating func table() throws -> LuauTable {
        let open = tokens[position]
        position += 1
        let lineStart = text[..<open.range.lowerBound].lastIndex(of: "\n").map { text.index(after: $0) }
            ?? text.startIndex
        let indent = String(text[lineStart ..< open.range.lowerBound].prefix { $0 == " " || $0 == "\t" })
        var result = LuauTable(bodyStart: open.range.upperBound, indent: indent)
        var nextIndex = 1
        while true {
            guard tokens.indices.contains(position) else { throw error("table is missing its closing }") }
            if isSymbol("}", at: position) {
                position += 1
                return result
            }
            let key = try fieldKey(nextIndex: &nextIndex)
            let fieldValue = try value()
            if let key {
                result.fields.append(.init(key: key, value: fieldValue))
            }
            if isSymbol(",", at: position) || isSymbol(";", at: position) {
                position += 1
            } else if !isSymbol("}", at: position) {
                throw error("expected , or } in table")
            }
        }
    }

    /// The key of the next field: `name =`, `[expr] =`, or the next position. Nil for a key that isn't a literal.
    private mutating func fieldKey(nextIndex: inout Int) throws -> LuauTable.Key? {
        if case let .name(name) = tokens[position].kind, isSymbol("=", at: position + 1) {
            position += 2
            return .name(name)
        }
        guard isSymbol("[", at: position) else {
            nextIndex += 1
            return .index(nextIndex - 1)
        }
        position += 1
        let keyValue = try value()
        guard isSymbol("]", at: position), isSymbol("=", at: position + 1) else {
            throw error("expected ] = after a table key")
        }
        position += 2
        switch keyValue {
        case let .string(name, _): return .name(name)
        case let .number(number) where number == number.rounded(): return .index(Int(number))
        default: return nil
        }
    }

    /// One field value. Literals are read; anything else is skipped up to the next `,` `;` `}` or `]`.
    private mutating func value() throws -> LuauValue {
        let start = position
        if let literal = try literal(), isValueEnd(at: position) {
            return literal
        }
        position = start
        try skipExpression()
        return .unknown
    }

    private mutating func literal() throws -> LuauValue? {
        guard tokens.indices.contains(position) else { return nil }
        let token = tokens[position]
        switch token.kind {
        case let .string(value):
            position += 1
            return .string(value, range: token.range)
        case let .number(value):
            position += 1
            return .number(value)
        case .name("true"):
            position += 1
            return .bool(true)
        case .name("false"):
            position += 1
            return .bool(false)
        case .name("nil"):
            position += 1
            return .nil
        case .symbol("-"):
            guard tokens.indices.contains(position + 1), case let .number(value) = tokens[position + 1].kind else {
                return nil
            }
            position += 2
            return .number(-value)
        case .symbol("{"):
            return try .table(table())
        default:
            return nil
        }
    }

    private func isValueEnd(at index: Int) -> Bool {
        ["}", ",", ";", "]"].contains { isSymbol($0, at: index) }
    }

    /// Skips an expression, counting brackets and `function … end` bodies so their commas don't end it early.
    private mutating func skipExpression() throws {
        var brackets = 0
        var blocks = 0
        while tokens.indices.contains(position) {
            let kind = tokens[position].kind
            if brackets == 0, blocks == 0, isValueEnd(at: position) {
                return
            }
            switch kind {
            case .symbol("{"), .symbol("("), .symbol("["): brackets += 1
            case .symbol("}"), .symbol(")"), .symbol("]"): brackets -= 1
            case .name("function"), .name("do"), .name("repeat"): blocks += 1
            // Inside a function `if` opens a block; in an expression it's an if-expression without `end`.
            case .name("if") where blocks > 0: blocks += 1
            case .name("end"), .name("until"): blocks -= 1
            default: break
            }
            if brackets < 0 {
                throw error("unbalanced brackets")
            }
            position += 1
        }
        throw error("table is missing its closing }")
    }
}
