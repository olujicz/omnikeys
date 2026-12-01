import Foundation
@testable import OmniKeysCore
import Testing

struct LuauSettingsReaderTests {
    @Test func luauFixtureMatchesTOMLFixture() throws {
        let toml = try OmniWMSettings.parse(Fixture.text("settings.toml"), appName: AppNames.fallback(for:))
        let luau = try OmniWMSettings.parse(
            Fixture.text("settings.luau"),
            format: .luau,
            appName: AppNames.fallback(for:)
        )
        #expect(luau == toml)
        #expect(!luau.hotkeys.isEmpty)
    }

    @Test func readsReturnedTableDirectlyOrThroughALocal() throws {
        let direct = try LuauSettingsReader.root(of: "return { general = { hyperKeyModifiers = 'Control' } }")
        #expect(direct.optionalTable("general")?.optionalString("hyperKeyModifiers") == "Control")

        let typed = try LuauSettingsReader.root(of: """
        --!strict
        local helper = { gaps = 1 }
        local settings: { [string]: any } = { general = { hyperKeyModifiers = "Option" } }
        return settings
        """)
        #expect(typed.optionalTable("general")?.optionalString("hyperKeyModifiers") == "Option")
    }

    @Test func codeValuesReadAsUnknownWithoutHidingTheRest() throws {
        let root = try LuauSettingsReader.root(of: """
        local sizes = require("./sizes")
        local settings: OmniWMSettings = {
            gaps = { size = 4 * 2, outer = sizes.outer },
            focus = { followsMouse = if sizes.big then true else false },
            callback = function(a, b) if a then return a, b end return b, a end,
            hotkeys = {
                { binding = "Hyper+" .. "O", id = "toggleOverview" },
                { binding = "Hyper+Space", id = "openCommandPalette" }, -- comment, with comma
            },
        }
        return settings
        """)
        #expect(root.optionalTable("gaps")?.value("size") == .unknown)
        #expect(root.tables("hotkeys").count == 2)
        #expect(root.tables("hotkeys")[0].value("binding") == .unknown)
        #expect(root.tables("hotkeys")[1].optionalString("binding") == "Hyper+Space")
    }

    @Test func decodesStringsAndKeys() throws {
        let root = try LuauSettingsReader.root(of: #"""
        return {
            ["end"] = "a\"b\\c\n\u{1F600}\65",
            single = 'it\'s',
            long = [==[
        raw ]] text]==],
            --[[ block
                 comment ]]
            tick = `plain`,
            list = { 10, -2.5, 0x10, 1_000; true, nil },
        }
        """#)
        #expect(root.optionalString("end") == "a\"b\\c\n😀A")
        #expect(root.optionalString("single") == "it's")
        #expect(root.optionalString("long") == "raw ]] text")
        #expect(root.optionalString("tick") == "plain")
        #expect(root.optionalTable("list")?.elements == [
            .number(10), .number(-2.5), .number(16), .number(1000), .bool(true), .nil,
        ])
    }

    @Test func stringRangesCoverTheLiteral() throws {
        let text = "return { binding = \"Hyper+H\" }"
        guard case let .string(_, range) = try LuauSettingsReader.root(of: text).value("binding") else {
            Issue.record("binding is not a string")
            return
        }
        #expect(text[range] == "\"Hyper+H\"")
    }

    @Test func rejectsFilesWithoutAReadableTable() {
        #expect(throws: LuauSettingsReader.ParseError.self) {
            try LuauSettingsReader.root(of: "return makeSettings()")
        }
        #expect(throws: LuauSettingsReader.ParseError.self) {
            try LuauSettingsReader.root(of: "local settings = { a = 1 ")
        }
        #expect(throws: LuauSettingsReader.ParseError.self) {
            try LuauSettingsReader.root(of: "-- empty")
        }
    }

    @Test func applyReplacesLuauBindingsInPlace() throws {
        let original = """
        --!strict
        local settings: OmniWMSettings = {
            general = {
                animationsEnabled = true, -- keep me
                hyperKeyModifiers = "Control+Option+Command",
            },
            hotkeys = {
                { binding = "Hyper+S", id = "toggleScratchpad.1" },
                {
                    binding = "Hyper+H",
                    id = "focus.left",
                    modeKey = "H",
                },
            },
        }
        return settings
        """
        let document = ShortcutTransferDocument(
            hyperKeyModifiers: "Control+Option+Shift",
            hotkeys: [
                ShortcutTransferHotkey(id: "toggleScratchpad.1", binding: "Unassigned"),
                ShortcutTransferHotkey(id: "focus.left", binding: "Hyper+J"),
            ]
        )
        let updated = try ShortcutTransfer.apply(document, to: original, format: .luau)
        let expected = original
            .replacingOccurrences(of: "\"Control+Option+Command\"", with: "\"Control+Option+Shift\"")
            .replacingOccurrences(of: "\"Hyper+S\"", with: "\"Unassigned\"")
            .replacingOccurrences(of: "\"Hyper+H\"", with: "\"Hyper+J\"")
        #expect(updated == expected)
    }

    @Test func applyAddsHyperModifiersToLuau() throws {
        let document = ShortcutTransferDocument(hyperKeyModifiers: "Option", hotkeys: [])

        let withGeneral = "local settings = {\n    general = { animationsEnabled = true },\n}\nreturn settings\n"
        let updated = try ShortcutTransfer.apply(document, to: withGeneral, format: .luau)
        #expect(try OmniWMSettings.parse(updated, format: .luau, appName: { $0 }).hyperModifiers == "Option")
        #expect(updated.contains("animationsEnabled = true"))

        let bare = try ShortcutTransfer.apply(document, to: "return { gaps = { size = 8 } }", format: .luau)
        #expect(try OmniWMSettings.parse(bare, format: .luau, appName: { $0 }).hyperModifiers == "Option")
    }

    @Test func applyRefusesLuauBindingsSetByCodeOrMissing() {
        let text = "return { hotkeys = { { binding = key(\"O\"), id = \"toggleOverview\" } } }"
        let computed = ShortcutTransferDocument(
            hyperKeyModifiers: "Option",
            hotkeys: [ShortcutTransferHotkey(id: "toggleOverview", binding: "Hyper+O")]
        )
        #expect(throws: ShortcutTransferError.self) {
            try ShortcutTransfer.apply(computed, to: text, format: .luau)
        }
        let missing = ShortcutTransferDocument(
            hyperKeyModifiers: "Option",
            hotkeys: [ShortcutTransferHotkey(id: "missing.action", binding: "Hyper+M")]
        )
        #expect(throws: ShortcutTransferError.actionNotFound("missing.action")) {
            try ShortcutTransfer.apply(missing, to: text, format: .luau)
        }
    }
}
