/// Reads the table that OmniWM's `settings.luau` returns, without running any Luau.
///
/// OmniWM writes the file as one literal table (`local settings: OmniWMSettings = { … } return settings`), and the
/// Settings window keeps it that way. Users may add code (`4 * 2`, locals, `require`); values the reader can't take
/// literally become `.unknown` and read as missing, so one formula doesn't hide every shortcut.
public enum LuauSettingsReader {
    public struct ParseError: Error, Equatable, Sendable, CustomStringConvertible {
        public let message: String
        public let line: Int

        public var description: String {
            "line \(line): \(message)"
        }
    }

    /// The table the file returns.
    public static func root(of text: String) throws -> LuauTable {
        var parser = try LuauParser(text)
        return try parser.returnedTable()
    }
}

public indirect enum LuauValue: Equatable, Sendable {
    /// `range` covers the literal in the source, quotes included, so a writer can replace just the value.
    case string(String, range: Range<String.Index>)
    case number(Double)
    case bool(Bool)
    case table(LuauTable)
    case `nil`
    /// An expression the reader doesn't evaluate.
    case unknown
}

public struct LuauTable: Equatable, Sendable {
    public enum Key: Equatable, Sendable {
        case name(String)
        case index(Int)
    }

    public struct Field: Equatable, Sendable {
        public let key: Key
        public let value: LuauValue
    }

    public var fields: [Field] = []
    /// Position just after the opening `{`, where a writer can add fields.
    public var bodyStart: String.Index
    /// Indentation of the line holding the opening `{`.
    public var indent: String

    public func value(_ key: String) -> LuauValue? {
        fields.last { $0.key == .name(key) }?.value
    }

    /// Positional entries (`{ a, b }`) in order.
    public var elements: [LuauValue] {
        fields.compactMap {
            if case .index = $0.key {
                $0.value
            } else {
                nil
            }
        }
    }

    func optionalString(_ key: String) -> String? {
        if case let .string(value, _) = value(key) {
            value
        } else {
            nil
        }
    }

    func optionalBool(_ key: String) -> Bool? {
        if case let .bool(value) = value(key) {
            value
        } else {
            nil
        }
    }

    func optionalTable(_ key: String) -> LuauTable? {
        if case let .table(value) = value(key) {
            value
        } else {
            nil
        }
    }

    /// Tables in an array (`hotkeys = { { … }, { … } }`), in file order; empty when missing.
    func tables(_ key: String) -> [LuauTable] {
        optionalTable(key)?.elements.compactMap {
            if case let .table(table) = $0 {
                table
            } else {
                nil
            }
        } ?? []
    }
}
