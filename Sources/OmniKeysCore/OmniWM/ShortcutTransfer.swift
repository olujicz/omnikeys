import Foundation

public struct ShortcutTransferHotkey: Codable, Equatable, Sendable {
    public let id: String
    public let binding: String

    public init(id: String, binding: String) {
        self.id = id
        self.binding = binding
    }
}

public struct ShortcutTransferDocument: Codable, Equatable, Sendable {
    public static let currentFormatVersion = 1

    public let formatVersion: Int
    public let hyperKeyModifiers: String
    public let hotkeys: [ShortcutTransferHotkey]

    public init(
        formatVersion: Int = ShortcutTransferDocument.currentFormatVersion,
        hyperKeyModifiers: String,
        hotkeys: [ShortcutTransferHotkey]
    ) {
        self.formatVersion = formatVersion
        self.hyperKeyModifiers = hyperKeyModifiers
        self.hotkeys = hotkeys
    }
}

public enum ShortcutTransferError: Error, Equatable, Sendable, LocalizedError {
    case invalidDocument(String)
    case unsupportedVersion(Int)
    case duplicateAction(String)
    case actionNotFound(String)
    case invalidSettings(String)

    public var errorDescription: String? {
        switch self {
        case let .invalidDocument(message), let .invalidSettings(message): message
        case let .unsupportedVersion(version): "This shortcut export uses an unsupported format version (\(version))."
        case let .duplicateAction(id): "The export contains the shortcut action “\(id)” more than once."
        case let .actionNotFound(id): "The destination OmniWM settings do not contain the shortcut action “\(id)”."
        }
    }
}

/// Encodes shortcut bindings for transfer between OmniWM installations.
public enum ShortcutTransfer {
    public static func export(settings: OmniWMSettings) throws -> Data {
        let document = ShortcutTransferDocument(
            hyperKeyModifiers: settings.hyperModifiers,
            // Unassigned actions travel too, so importing clears those bindings on the other Mac.
            hotkeys: settings.hotkeys.map { ShortcutTransferHotkey(id: $0.id, binding: $0.binding) }
                + settings.unassigned.map { ShortcutTransferHotkey(id: $0, binding: "Unassigned") }
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(document)
    }

    public static func `import`(data: Data) throws -> ShortcutTransferDocument {
        let document: ShortcutTransferDocument
        do {
            document = try JSONDecoder().decode(ShortcutTransferDocument.self, from: data)
        } catch {
            throw ShortcutTransferError.invalidDocument("The file is not a valid OmniKeys shortcut export.")
        }
        guard document.formatVersion == ShortcutTransferDocument.currentFormatVersion else {
            throw ShortcutTransferError.unsupportedVersion(document.formatVersion)
        }
        guard !document.hyperKeyModifiers.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ShortcutTransferError.invalidDocument("Hyper key modifiers cannot be empty.")
        }
        var ids = Set<String>()
        for hotkey in document.hotkeys {
            guard !hotkey.id.isEmpty, !hotkey.binding.isEmpty,
                  !hotkey.id.contains("\n"), !hotkey.binding.contains("\n")
            else {
                throw ShortcutTransferError
                    .invalidDocument("Every shortcut must have a non-empty, single-line id and binding.")
            }
            guard ids.insert(hotkey.id).inserted else {
                throw ShortcutTransferError.duplicateAction(hotkey.id)
            }
        }
        return document
    }

    /// Updates only the Hyper key modifiers and the hotkey bindings.
    /// All other OmniWM settings remain byte-for-byte unchanged apart from line endings.
    public static func apply(
        _ document: ShortcutTransferDocument,
        to settingsText: String,
        format: OmniWMSettingsFormat = .toml
    ) throws -> String {
        if format == .luau {
            return try applyLuau(document, to: settingsText)
        }
        do {
            _ = try OmniWMSettings.parse(settingsText, appName: { $0 })
        } catch {
            throw ShortcutTransferError.invalidSettings("OmniWM settings.toml is not valid TOML.")
        }

        var lines = settingsText.components(separatedBy: "\n")
        let bindingLines = hotkeyBindingLines(in: lines)
        for hotkey in document.hotkeys where bindingLines[hotkey.id] == nil {
            throw ShortcutTransferError.actionNotFound(hotkey.id)
        }
        for hotkey in document.hotkeys {
            guard let lineIndex = bindingLines[hotkey.id] else { continue }
            lines[lineIndex] = replacingQuotedValue(in: lines[lineIndex], key: "binding", value: hotkey.binding)
        }
        setHyperKeyModifiers(document.hyperKeyModifiers, in: &lines)
        return lines.joined(separator: "\n")
    }

    /// settings.luau: replaces the string literals in place, so code and comments around them survive.
    private static func applyLuau(_ document: ShortcutTransferDocument, to text: String) throws -> String {
        let root: LuauTable
        do {
            root = try LuauSettingsReader.root(of: text)
        } catch {
            throw ShortcutTransferError.invalidSettings("OmniKeys can't read OmniWM's settings.luau (\(error)).")
        }
        var bindings: [String: LuauValue] = [:]
        for hotkey in root.tables("hotkeys") {
            if let id = hotkey.optionalString("id"), bindings[id] == nil {
                bindings[id] = hotkey.value("binding") ?? .unknown
            }
        }
        var edits: [(range: Range<String.Index>, text: String)] = []
        for hotkey in document.hotkeys {
            guard let binding = bindings[hotkey.id] else { throw ShortcutTransferError.actionNotFound(hotkey.id) }
            guard case let .string(_, range) = binding else {
                throw ShortcutTransferError.invalidSettings(
                    "The binding for “\(hotkey.id)” in settings.luau is set by code, so OmniKeys can't change it."
                )
            }
            edits.append((range, luauString(hotkey.binding)))
        }
        try edits.append(hyperModifiersEdit(document.hyperKeyModifiers, root: root))
        var result = text
        for edit in edits.sorted(by: { $0.range.lowerBound > $1.range.lowerBound }) {
            result.replaceSubrange(edit.range, with: edit.text)
        }
        return result
    }

    /// Sets `general.hyperKeyModifiers`, adding the key or the `general` table when missing.
    private static func hyperModifiersEdit(
        _ modifiers: String,
        root: LuauTable
    ) throws -> (range: Range<String.Index>, text: String) {
        let general = root.optionalTable("general")
        switch general?.value("hyperKeyModifiers") {
        case let .string(_, range):
            return (range, luauString(modifiers))
        case nil:
            let line = "hyperKeyModifiers = \(luauString(modifiers)),"
            if let general {
                return (general.bodyStart ..< general.bodyStart, "\n\(general.indent)    \(line)")
            }
            let indent = root.indent
            return (
                root.bodyStart ..< root.bodyStart,
                "\n\(indent)    general = {\n\(indent)        \(line)\n\(indent)    },"
            )
        default:
            throw ShortcutTransferError.invalidSettings(
                "general.hyperKeyModifiers in settings.luau is set by code, so OmniKeys can't change it."
            )
        }
    }

    private static func luauString(_ value: String) -> String {
        tomlString(value) // TOML basic strings and Luau double-quoted strings escape \ and " the same way
    }

    /// The line holding `binding = "…"` for each `[[hotkeys]]` block, by action id (first block wins).
    private static func hotkeyBindingLines(in lines: [String]) -> [String: Int] {
        var result: [String: Int] = [:]
        var index = 0
        while index < lines.count {
            guard lines[index].trimmingCharacters(in: .whitespacesAndNewlines) == "[[hotkeys]]" else {
                index += 1
                continue
            }
            let end = sectionEnd(after: index, in: lines)
            var id: String?
            var bindingLine: Int?
            for lineIndex in (index + 1) ..< end {
                if let value = quotedValue(in: lines[lineIndex], key: "id") {
                    id = value
                }
                if quotedValue(in: lines[lineIndex], key: "binding") != nil {
                    bindingLine = lineIndex
                }
            }
            if let id, let bindingLine, result[id] == nil {
                result[id] = bindingLine
            }
            index = end
        }
        return result
    }

    /// Sets `[general].hyperKeyModifiers`, adding the key or the whole table when missing.
    private static func setHyperKeyModifiers(_ modifiers: String, in lines: inout [String]) {
        guard let header = lines
            .firstIndex(where: { $0.trimmingCharacters(in: .whitespacesAndNewlines) == "[general]" })
        else {
            // Append: a header at the top would capture any root-level keys above the first table.
            while lines.last?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                lines.removeLast()
            }
            lines += ["", "[general]", "hyperKeyModifiers = \(tomlString(modifiers))", ""]
            return
        }
        let end = sectionEnd(after: header, in: lines)
        if let line = (header + 1 ..< end)
            .first(where: { quotedValue(in: lines[$0], key: "hyperKeyModifiers") != nil })
        {
            lines[line] = replacingQuotedValue(in: lines[line], key: "hyperKeyModifiers", value: modifiers)
        } else {
            lines.insert("hyperKeyModifiers = \(tomlString(modifiers))", at: header + 1)
        }
    }

    /// Index of the next table header after `header`, or the end of the file.
    private static func sectionEnd(after header: Int, in lines: [String]) -> Int {
        lines[(header + 1)...].firstIndex { $0.trimmingCharacters(in: .whitespaces).hasPrefix("[") } ?? lines.count
    }

    private static func quotedValue(in line: String, key: String) -> String? {
        quotedAssignment(in: line, key: key)?.value
    }

    /// Replaces only the quoted value, keeping spacing, a trailing comment and a CR line ending.
    private static func replacingQuotedValue(in line: String, key: String, value: String) -> String {
        guard let assignment = quotedAssignment(in: line, key: key) else { return line }
        var result = line
        result.replaceSubrange(assignment.range, with: tomlString(value))
        return result
    }

    /// Reads `key = "value"`, allowing any spacing around `=`, a trailing `# comment` and a CR line ending.
    /// Returns the decoded value and the range of the quoted string, quotes included.
    private static func quotedAssignment(in line: String, key: String) -> (value: String, range: Range<String.Index>)? {
        var index = line.firstIndex { $0 != " " && $0 != "\t" } ?? line.endIndex
        guard line[index...].hasPrefix(key) else { return nil }
        index = line.index(index, offsetBy: key.count)
        func skipSpace() {
            while index < line.endIndex, line[index] == " " || line[index] == "\t" {
                index = line.index(after: index)
            }
        }
        skipSpace()
        guard index < line.endIndex, line[index] == "=" else { return nil }
        index = line.index(after: index)
        skipSpace()
        guard index < line.endIndex, line[index] == "\"" else { return nil }
        let start = index
        var value = ""
        index = line.index(after: index)
        while index < line.endIndex, line[index] != "\"" {
            if line[index] == "\\" {
                index = line.index(after: index)
                guard index < line.endIndex else { return nil }
            }
            value.append(line[index])
            index = line.index(after: index)
        }
        guard index < line.endIndex else { return nil }
        index = line.index(after: index)
        let range = start ..< index
        skipSpace()
        let rest = line[index...]
        guard rest.isEmpty || rest == "\r" || rest.hasPrefix("#") else { return nil }
        return (value, range)
    }

    private static func tomlString(_ value: String) -> String {
        "\"" + value.replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }
}
