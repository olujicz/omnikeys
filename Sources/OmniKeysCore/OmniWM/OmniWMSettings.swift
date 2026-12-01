import TOMLDecoder

public struct OmniWMHotkey: Equatable, Sendable {
    public let id: String
    public let binding: String

    public init(id: String, binding: String) {
        self.id = id
        self.binding = binding
    }
}

public struct OmniWMWorkspace: Equatable, Sendable {
    public var name: String
    public var displayName: String
    /// Monitor name for a specific display, otherwise the assignment type ("main", "secondary").
    public var display: String
    public var apps: [String]

    public init(name: String = "", displayName: String = "", display: String = "", apps: [String] = []) {
        self.name = name
        self.displayName = displayName
        self.display = display
        self.apps = apps
    }
}

/// Which file OmniWM keeps its settings in: `settings.luau` since the 0.8 canaries, `settings.toml` before.
public enum OmniWMSettingsFormat: Equatable, Sendable {
    case luau
    case toml

    /// Picks the format from the file name; anything but `.luau` is TOML.
    public init(path: String) {
        self = path.hasSuffix(".luau") ? .luau : .toml
    }

    public var fileName: String {
        switch self {
        case .luau: "settings.luau"
        case .toml: "settings.toml"
        }
    }
}

/// Read access shared by OmniWM's TOML and Luau settings, so one parser serves both.
protocol SettingsTableReading {
    func optionalString(_ key: String) -> String?
    func optionalBool(_ key: String) -> Bool?
    func optionalTable(_ key: String) -> Self?
    func tables(_ key: String) -> [Self]
}

extension TOMLTable: SettingsTableReading {}
extension LuauTable: SettingsTableReading {}

/// The parts of OmniWM's settings the cheat sheet shows.
public struct OmniWMSettings: Equatable, Sendable {
    public static let defaultHyperModifiers = "Control+Option+Command"

    public var hotkeys: [OmniWMHotkey]
    /// Actions bound to "Unassigned". Kept so Export carries them and Import clears those bindings elsewhere.
    public var unassigned: [String] = []
    /// ⌘Tab / ⌥Tab of OmniWM's window switcher. Kept apart from `hotkeys` so Export never writes them as hotkeys.
    public var switcherHotkeys: [OmniWMHotkey] = []
    /// Single keys (`modeKey`) that run an action in Window or Prefix mode; `binding` holds the mode key ("H",
    /// "Shift+R").
    public var modeKeys: [OmniWMHotkey] = []
    public var workspaces: [OmniWMWorkspace]
    public var floating: [String]
    public var hyperModifiers: String

    public init(
        hotkeys: [OmniWMHotkey] = [],
        workspaces: [OmniWMWorkspace] = [],
        floating: [String] = [],
        hyperModifiers: String = OmniWMSettings.defaultHyperModifiers
    ) {
        self.hotkeys = hotkeys
        self.workspaces = workspaces
        self.floating = floating
        self.hyperModifiers = hyperModifiers
    }

    /// - Parameter appName: display name for a bundle id (the app passes an NSWorkspace lookup).
    /// - Parameter format: the file's format; see `OmniWMSettingsFormat(path:)`.
    public static func parse(
        _ text: String,
        format: OmniWMSettingsFormat = .toml,
        appName: (String) -> String
    ) throws -> OmniWMSettings {
        switch format {
        case .toml: try parse(root: TOMLTable(source: text), appName: appName)
        case .luau: try parse(root: LuauSettingsReader.root(of: text), appName: appName)
        }
    }

    private static func parse(root: some SettingsTableReading, appName: (String) -> String) -> OmniWMSettings {
        var settings = OmniWMSettings()
        if let hyper = root.optionalTable("general")?.optionalString("hyperKeyModifiers") {
            settings.hyperModifiers = hyper
        }
        let bindings = root.tables("hotkeys").compactMap { table in
            table.optionalString("id").flatMap { id in table.optionalString("binding").map { (id, $0) } }
        }
        settings.hotkeys = bindings.filter { $0.1 != "Unassigned" }.map { OmniWMHotkey(id: $0.0, binding: $0.1) }
        settings.unassigned = bindings.filter { $0.1 == "Unassigned" }.map(\.0)
        settings.modeKeys = root.tables("hotkeys").compactMap { table in
            guard let id = table.optionalString("id"), let key = table.optionalString("modeKey"),
                  !key.isEmpty, key != "Unassigned" else { return nil }
            return OmniWMHotkey(id: id, binding: key)
        }
        if let switcher = root.optionalTable("windowSwitcher") {
            settings.switcherHotkeys = switcherHotkeys(switcher)
        }
        settings.workspaces = root.tables("workspaces").map { workspace($0) }
        for rule in root.tables("appRules") {
            guard let bundleID = rule.optionalString("bundleId") else { continue }
            let name = appName(bundleID)
            // An empty name is an app the sheet can't name (an uninstalled web app): skip it.
            if name.isEmpty {
                continue
            }
            if let target = rule.optionalString("assignToWorkspace"),
               let index = settings.workspaces.firstIndex(where: { $0.name == target })
            {
                if !settings.workspaces[index].apps.contains(name) {
                    settings.workspaces[index].apps.append(name)
                }
            }
            if rule.optionalString("layout") == "float", !settings.floating.contains(name) {
                settings.floating.append(name)
            }
        }
        return settings
    }

    /// Defaults match OmniWM: off; ⌘Tab = active workspace, ⌥Tab = all workspaces.
    private static func switcherHotkeys(_ table: some SettingsTableReading) -> [OmniWMHotkey] {
        guard table.optionalBool("enabled") == true else { return [] }
        let shortcuts = [
            ("Command+Tab", table.optionalString("commandTab") ?? "activeWorkspace"),
            ("Option+Tab", table.optionalString("optionTab") ?? "allWorkspaces"),
        ]
        return shortcuts.compactMap { binding, scope in
            scope == "disabled" ? nil : OmniWMHotkey(id: "windowSwitcher.\(scope)", binding: binding)
        }
    }

    private static func workspace(_ table: some SettingsTableReading) -> OmniWMWorkspace {
        var workspace = OmniWMWorkspace(
            name: table.optionalString("name") ?? "",
            displayName: table.optionalString("displayName") ?? ""
        )
        if let assignment = table.optionalTable("monitorAssignment") {
            let type = assignment.optionalString("type") ?? ""
            workspace.display = type == "specificDisplay"
                ? assignment.optionalTable("output")?.optionalString("name") ?? ""
                : type
        }
        return workspace
    }
}
