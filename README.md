# OmniKeys

A floating cheat sheet for your [OmniWM](https://github.com/OmniNull/OmniWM) keyboard shortcuts.

![CI](https://github.com/olujicz/omnikeys/actions/workflows/ci.yml/badge.svg)

![OmniKeys](.github/screenshot.png)

OmniKeys reads your shortcuts from OmniWM's settings, so the sheet is always current. It reads `~/.config/omniwm/settings.luau` (OmniWM 0.8 canaries and later) and falls back to `settings.toml` for older OmniWM.

## Install

```sh
brew trust --cask olujicz/tap/omnikeys   # Homebrew 7 and later
brew install --cask olujicz/tap/omnikeys
```

Or download the zip from [Releases](https://github.com/olujicz/omnikeys/releases) and move `OmniKeys.app` to Applications.

Requires macOS 14 or later and OmniWM.

## Use

Press ✦ Hyper + / to open the sheet. Hyper is the set of modifiers that OmniWM's Hyper key sends.

Esc, the same hotkey, or a click outside the sheet closes it. ⌘, opens Settings.

The menu-bar icon offers the same actions, plus Launch at Login. It also lists any problems with your settings.

Use Export Shortcuts… and Import Shortcuts… in the menu-bar menu to transfer assigned OmniWM shortcuts and Hyper key modifiers between Macs. Imports preserve workspaces and other OmniWM settings, and save a timestamped backup of the existing settings file first.

## Settings

Choose Settings… from the menu-bar icon, or press ⌘, while the sheet is open. Changes apply immediately.

Settings are stored in `~/.config/omnikeys/config.toml`, with every option documented inline. You can also edit the file directly (Open Settings File… in the menu); changes apply within a second, and Settings keeps your comments when it saves.

## Troubleshooting

**The hotkey does nothing.** Another app owns it. The menu shows ⚠︎. Pick another hotkey in Settings.

**"OmniWM settings not found".** Open OmniWM once so it writes its settings.

**Shortcuts missing from the sheet.** OmniKeys reads the literal values in `settings.luau` without running it. A binding computed by code (`"Hyper+" .. key`) or added in `init.luau` doesn't show up.

**Logs.**

```sh
log stream --predicate 'subsystem == "rs.in.olujic.omnikeys"'
```

**Uninstall.**

```sh
brew uninstall --zap --cask omnikeys
```

## Build from source

You need Xcode 26 or later, [mise](https://mise.jdx.dev) and Homebrew.

```sh
make bootstrap     # install tools, generate the project
make run           # build and launch the debug app
make test          # run the tests
make install-dev   # install a Release build to ~/Applications
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for more.

## License

[MIT](LICENSE)
