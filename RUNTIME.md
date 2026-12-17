# Shell runtime and credits

## Install the shell runtime

Skip this step if Cykler Caelestia already works. The theme includes the shell QML and assets. The compiled Caelestia plugin and Quickshell runtime come from the upstream project. Review its installer before running it.

```bash
git clone https://github.com/cykler01/cykler-caelestia.git
cd cykler-caelestia
git checkout 87b1bef95fc3d4a456dc5a898066855b82f189f1
./install.sh --terminal --no-ping
cd ..
```

Skip the optional Hyprland keybinds and login screen in the upstream installer. Install the Caelestia CLI for palette switching. The configured shortcuts use Kitty, Neovim and Nautilus. Verify that `qs --version` and `caelestia --help` work before continuing.

## Files and credits

| Path | Contents |
| --- | --- |
| [.config/caelestia](.config/caelestia) | Shell preferences, per-display settings and Lyne Mono colors |
| [.config/quickshell/caelestia](.config/quickshell/caelestia) | Shell QML, nanoOS weather, services, scripts and assets |
| [.config/hypr](.config/hypr) | Hyprland Lua configuration, appearance and keybindings |
| [.local/bin](.local/bin) | Startup and palette helpers |
| [.local/state/caelestia](.local/state/caelestia) | Selected appearance, audio and display settings |

Based on [Cykler Caelestia](https://github.com/cykler01/cykler-caelestia) and [Caelestia Shell](https://github.com/caelestia-dots/shell). See [GPL v3](LICENSE) and [the bundled font license](.config/quickshell/caelestia/assets/google-sans-flex/LICENSE). Wallpaper from the Pond collection, credited to the Cleveland Museum of Art. Local chat history, usage databases, notifications, caches and prior file backups are excluded.
