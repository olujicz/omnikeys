/// Tokens of the Luau subset that settings files use.
struct LuauToken {
    enum Kind: Equatable {
        case name(String)
        case string(String)
        case number(Double)
        /// Punctuation and operators, longest match: `{`, `==`, `..`, `->`, …
        case symbol(String)
        /// Interpolated string with `{…}` inside; never taken literally.
        case opaque
    }

    let kind: Kind
    let range: Range<String.Index>
    let line: Int
}

struct LuauLexer {
    private let text: String
    private let scalars: String.UnicodeScalarView
    private var index: String.Index
    private var line = 1

    init(_ text: String) {
        self.text = text
        scalars = text.unicodeScalars
        index = scalars.startIndex
    }

    mutating func tokens() throws -> [LuauToken] {
        var result: [LuauToken] = []
        while let token = try next() {
            result.append(token)
        }
        return result
    }

    private func peek(_ offset: Int = 0) -> Unicode.Scalar? {
        var position = index
        for _ in 0 ..< offset {
            guard position < scalars.endIndex else { return nil }
            position = scalars.index(after: position)
        }
        return position < scalars.endIndex ? scalars[position] : nil
    }

    private mutating func advance() {
        if scalars[index] == "\n" {
            line += 1
        }
        index = scalars.index(after: index)
    }

    private func error(_ message: String) -> LuauSettingsReader.ParseError {
        .init(message: message, line: line)
    }

    private mutating func next() throws -> LuauToken? {
        try skipSpaceAndComments()
        guard let scalar = peek() else { return nil }
        let start = index
        let startLine = line
        func token(_ kind: LuauToken.Kind) -> LuauToken {
            LuauToken(kind: kind, range: start ..< index, line: startLine)
        }
        if scalar == "\"" || scalar == "'" {
            return try token(.string(quotedString()))
        }
        if scalar == "`" {
            return try token(interpolatedString())
        }
        if scalar == "[", let level = longBracketLevel() {
            return try token(.string(longString(level: level)))
        }
        if ("0" ... "9").contains(scalar) || (scalar == "." && peek(1).map { ("0" ... "9").contains($0) } == true) {
            return token(.number(number()))
        }
        if scalar == "_" || scalar.properties.isAlphabetic {
            var name = ""
            while let next = peek(), next == "_" || next.properties.isAlphabetic || ("0" ... "9").contains(next) {
                name.unicodeScalars.append(next)
                advance()
            }
            return token(.name(name))
        }
        for symbol in ["...", "..=", "//=", "==", "~=", "<=", ">=", "->", "::", "..", "+=", "-=", "*=", "/=", "%=",
                       "^=", "//"]
            where text.unicodeScalars[index...].starts(with: symbol.unicodeScalars)
        {
            symbol.unicodeScalars.forEach { _ in advance() }
            return token(.symbol(symbol))
        }
        advance()
        return token(.symbol(String(scalar)))
    }

    private mutating func skipSpaceAndComments() throws {
        while let scalar = peek() {
            if scalar.properties.isWhitespace {
                advance()
            } else if scalar == "-", peek(1) == "-" {
                advance()
                advance()
                if peek() == "[", let level = longBracketLevel() {
                    _ = try longString(level: level)
                } else {
                    while let next = peek(), next != "\n" {
                        advance()
                    }
                }
            } else {
                return
            }
        }
    }

    /// `[[` → 0, `[==[` → 2; nil when `[` doesn't open a long bracket.
    private func longBracketLevel() -> Int? {
        var level = 0
        while peek(level + 1) == "=" {
            level += 1
        }
        return peek(level + 1) == "[" ? level : nil
    }

    private mutating func longString(level: Int) throws -> String {
        for _ in 0 ..< level + 2 {
            advance()
        }
        if peek() == "\r" {
            advance()
        }
        if peek() == "\n" {
            advance() // a newline right after the opening bracket isn't part of the string
        }
        var value = String.UnicodeScalarView()
        while let scalar = peek() {
            if scalar == "]", (0 ..< level).allSatisfy({ peek($0 + 1) == "=" }), peek(level + 1) == "]" {
                for _ in 0 ..< level + 2 {
                    advance()
                }
                return String(value)
            }
            value.append(scalar)
            advance()
        }
        throw error("unfinished long string or comment")
    }

    private mutating func quotedString() throws -> String {
        let quote = peek()
        advance()
        var value = String.UnicodeScalarView()
        while let scalar = peek() {
            advance()
            if scalar == quote {
                return String(value)
            }
            if scalar == "\n" {
                break
            }
            if scalar == "\\" {
                try escape(into: &value)
            } else {
                value.append(scalar)
            }
        }
        throw error("unfinished string")
    }

    private mutating func escape(into value: inout String.UnicodeScalarView) throws {
        guard let scalar = peek() else { throw error("unfinished string") }
        advance()
        let simple: [Unicode.Scalar: Unicode.Scalar] = [
            "n": "\n", "t": "\t", "r": "\r", "a": "\u{07}", "b": "\u{08}", "f": "\u{0C}", "v": "\u{0B}",
            "\\": "\\", "\"": "\"", "'": "'", "\n": "\n",
        ]
        if let mapped = simple[scalar] {
            value.append(mapped)
        } else if scalar == "z" {
            while let next = peek(), next.properties.isWhitespace {
                advance()
            }
        } else if scalar == "x" {
            try value.append(hexEscape())
        } else if scalar == "u" {
            try value.append(unicodeEscape())
        } else if ("0" ... "9").contains(scalar) {
            try value.append(decimalEscape(first: scalar))
        } else {
            throw error("unknown escape \\\(scalar)")
        }
    }

    /// `\xHH`, after the `x`.
    private mutating func hexEscape() throws -> Unicode.Scalar {
        var hex = ""
        for _ in 0 ..< 2 {
            guard let digit = peek(), digit.properties.isASCIIHexDigit else { throw error("bad \\x escape") }
            hex.unicodeScalars.append(digit)
            advance()
        }
        return Unicode.Scalar(UInt8(hex, radix: 16) ?? 0)
    }

    /// `\u{HHHH}`, after the `u`.
    private mutating func unicodeEscape() throws -> Unicode.Scalar {
        guard peek() == "{" else { throw error("bad \\u escape") }
        advance()
        var hex = ""
        while let digit = peek(), digit != "}" {
            hex.unicodeScalars.append(digit)
            advance()
        }
        advance()
        guard let code = UInt32(hex, radix: 16), let decoded = Unicode.Scalar(code) else {
            throw error("bad \\u escape")
        }
        return decoded
    }

    /// `\ddd`: up to three decimal digits, the first already read.
    private mutating func decimalEscape(first: Unicode.Scalar) throws -> Unicode.Scalar {
        var digits = String(first)
        while digits.count < 3, let digit = peek(), ("0" ... "9").contains(digit) {
            digits.unicodeScalars.append(digit)
            advance()
        }
        guard let code = UInt8(digits) else { throw error("bad decimal escape") }
        return Unicode.Scalar(code)
    }

    /// Backtick strings: literal unless they interpolate.
    private mutating func interpolatedString() throws -> LuauToken.Kind {
        advance()
        var value = String.UnicodeScalarView()
        var interpolates = false
        var depth = 0
        while let scalar = peek() {
            advance()
            if depth == 0, scalar == "`" {
                return interpolates ? .opaque : .string(String(value))
            }
            if scalar == "\\" {
                try escape(into: &value)
            } else if scalar == "{" {
                interpolates = true
                depth += 1
            } else if scalar == "}", depth > 0 {
                depth -= 1
            } else {
                value.append(scalar)
            }
        }
        throw error("unfinished string")
    }

    private mutating func number() -> Double {
        var raw = ""
        if peek() == "0", peek(1) == "x" || peek(1) == "X" || peek(1) == "b" || peek(1) == "B" {
            let radix = peek(1) == "x" || peek(1) == "X" ? 16 : 2
            advance()
            advance()
            while let digit = peek(), digit.properties.isASCIIHexDigit || digit == "_" {
                raw.unicodeScalars.append(digit)
                advance()
            }
            return Double(UInt64(raw.filter { $0 != "_" }, radix: radix) ?? 0)
        }
        while let scalar = peek() {
            let isExponentSign = (scalar == "+" || scalar == "-") && (raw.last == "e" || raw.last == "E")
            guard ("0" ... "9").contains(scalar) || scalar == "." || scalar == "_" || scalar == "e" || scalar == "E"
                || isExponentSign
            else { break }
            raw.unicodeScalars.append(scalar)
            advance()
        }
        return Double(raw.filter { $0 != "_" }) ?? 0
    }
}
