import Foundation

/// Where OmniKeys and OmniWM keep their files.
public struct ConfigPaths: Equatable, Sendable {
    public let configFile: URL
    /// Where versions before 0.1 kept their settings, inside OmniWM's folder.
    public let legacyConfigFile: URL
    /// OmniWM's settings since the 0.8 canaries.
    public let omniWMLuauSettingsFile: URL
    /// OmniWM's settings before Luau; OmniWM leaves it behind after converting it.
    public let omniWMTOMLSettingsFile: URL

    public init(home: URL) {
        let dotConfig = home.appendingPathComponent(".config", isDirectory: true)
        configFile = dotConfig.appendingPathComponent("omnikeys/config.toml")
        omniWMLuauSettingsFile = dotConfig.appendingPathComponent("omniwm/settings.luau")
        omniWMTOMLSettingsFile = dotConfig.appendingPathComponent("omniwm/settings.toml")
        legacyConfigFile = dotConfig.appendingPathComponent("omniwm/omnikeys.toml")
    }
}

public extension ConfigPaths {
    /// The settings file OmniWM reads: settings.luau when it exists (OmniWM prefers it), else settings.toml,
    /// else settings.luau so a missing-file message names what current OmniWM writes.
    func omniWMSettingsFile(fileExists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) })
        -> URL
    {
        if fileExists(omniWMLuauSettingsFile.path) {
            return omniWMLuauSettingsFile
        }
        return fileExists(omniWMTOMLSettingsFile.path) ? omniWMTOMLSettingsFile : omniWMLuauSettingsFile
    }

    /// Every OmniWM settings file whose changes should trigger a reload.
    var omniWMSettingsFiles: [URL] {
        [omniWMLuauSettingsFile, omniWMTOMLSettingsFile]
    }
}

/// What to do about config.toml at launch (and on every reload, so a deleted file comes back).
public enum ConfigSetupAction: Equatable, Sendable {
    case useExisting
    /// Both files exist: use the new one and tell the user the old one is ignored.
    case useExistingIgnoringLegacy
    case moveLegacy
    case writeDefault

    public static func decide(configExists: Bool, legacyExists: Bool) -> ConfigSetupAction {
        switch (configExists, legacyExists) {
        case (true, false): .useExisting
        case (true, true): .useExistingIgnoringLegacy
        case (false, true): .moveLegacy
        case (false, false): .writeDefault
        }
    }
}

public enum ConfigMigration {
    public static func migratedText(_ legacyText: String, from legacyPath: String) -> String {
        "# Moved here from \(legacyPath) by OmniKeys. That file is no longer read.\n\n" + legacyText
    }
}
