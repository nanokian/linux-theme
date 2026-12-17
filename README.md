# Linux Theme

A nanoOS desktop theme for Hyprland by Nanokian. The dark olive palette comes from the included *Mount Starr King* wallpaper.

[![nanoOS desktop with the Mount Starr King wallpaper, workspace bar and desktop widgets](docs/desktop.webp)](docs/nano_theme.mp4)

**[Watch the desktop recording](docs/nano_theme.mp4)** · 13 seconds · 2560 × 1440 · MP4

## Dashboard and widgets

These screenshots come directly from the recording. The dashboard brings together the calendar, weather, system usage and music controls. The desktop widgets show tasks, GitHub activity, the current track and upcoming events.

<p align="center">
  <img src="docs/dashboard.webp" width="60%" alt="Open dashboard with calendar, weather, resource meters and music controls">
  <img src="docs/widgets.webp" width="33%" alt="Desktop widgets for tasks, GitHub, music and the daily schedule">
</p>

## Weather

Open the dashboard and tap the main weather icon to preview rain for eight seconds. Tap again to return early. The moon follows the weather location's day and night cycle. Humidity, apparent temperature and wind speed drive separate animations.

## Set up on Arch Linux

Use a Hyprland installation with Lua configuration support. Keep a working session or TTY available for recovery. The setup replaces your Hyprland settings, shell settings, widgets and selected helpers. **Run it as your regular user while logged out of Hyprland.**

### 1. Check the runtime

Follow the [runtime setup guide](RUNTIME.md) to install the required shell plugin and Quickshell. The shortcuts use Kitty, Neovim and Nautilus.

### 2. Review and apply the theme

```bash
git clone https://github.com/nanokian/linux-theme.git
cd linux-theme
./setup.sh
```

The first run lists the paths it will replace. Review [the startup commands](.config/hypr/hyprland/execs.lua), [keybindings](.config/hypr/variables.lua) and [shell settings](.config/caelestia/shell.json). The weather location defaults to Tehran. Change it in the weather settings.

```bash
./setup.sh --apply
```

Save the printed restore command. Each install creates its own backup under `~/.local/state/linux-theme.*`. The setup preserves your existing monitor state. The archived [monitor layout](.local/state/caelestia/monitors.json) disables eDP-1 and should only be used with a matching external display.

### 3. Start Hyprland

Sign in to Hyprland. The shell should start automatically. Open the wallpaper picker and choose [Mount Starr King](docs/mount-starr-king.jpg) from `~/Pictures/Wallpapers`. Press **Super + T** for Kitty or **Ctrl + Alt + Delete** for the session menu.

If the bar is missing, check `~/.local/state/hypr-startup/latest.log` and run `hyprctl configerrors`. If no shell is running, try `qs -c caelestia` in a terminal to see import errors.

### Restore the previous setup

Leave Hyprland and run the exact `bash …/restore.sh` command printed during setup. It restores the saved paths and keeps the displaced theme files under the backup's `replaced` directory. It does not uninstall upstream packages or undo manual wallpaper changes.

[Runtime details, configuration paths and credits](RUNTIME.md) · [License](LICENSE)
