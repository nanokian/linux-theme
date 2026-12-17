#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
paths=(.config/caelestia .config/quickshell/caelestia .config/hypr
       .local/bin/{nanoos-theme,nanoos-schemes,hypr-shell-start}
       .local/share/icons/hicolor/scalable/apps/nanogram.svg
       .local/state/caelestia/{scheme,night-mode,equalizer,wallpaper-modes}.json
       Pictures/Wallpapers/mount-starr-king.jpg)
if [[ ${1:-} != --apply ]]; then
    printf 'Would replace %s\n' "${paths[@]}"
    echo "Use --apply after installing Cykler Caelestia and reviewing the README."
    exit 0
fi
runtime="$HOME/.local/opt/cykler/runtime/bin/quickshell"
if [[ ! -x "$runtime" || ! -x "$HOME/.local/opt/cykler/bin/qs" ]]; then
    command -v qs >/dev/null || { echo "Install Quickshell first." >&2; exit 1; }
    use_system=true
else
    use_system=false
fi
umask 077
mkdir -p "$HOME/.local/state"
backup=$(mktemp -d "$HOME/.local/state/linux-theme.XXXXXXXX")
printf 'Backup saved in %s\n' "$backup"
printf '#!/usr/bin/env bash\nset -eu\ncd "$(dirname "$0")"\nmkdir -p replaced\n' > "$backup/restore.sh"
printf '[[ ! -e replaced/.done ]] || exit 1\n touch replaced/.done\n' >> "$backup/restore.sh"
for p in "${paths[@]}"; do
    src=$p
    [[ $p != Pictures/* ]] || src=docs/mount-starr-king.jpg
    dest=$HOME/$p
    mkdir -p "$(dirname "$dest")" "$backup/old/$(dirname "$p")"
    if [[ -e "$dest" || -L "$dest" ]]; then
        mv -- "$dest" "$backup/old/$p"
    fi
    printf 'mkdir -p %q\n' "replaced/$(dirname "$p")" >> "$backup/restore.sh"
    printf 'if [[ -e %q || -L %q ]]; then mv -- %q %q; fi\n' "$dest" "$dest" "$dest" "replaced/$p" >> "$backup/restore.sh"
    printf 'if [[ -e %q || -L %q ]]; then mv -- %q %q; fi\n' "old/$p" "old/$p" "old/$p" "$dest" >> "$backup/restore.sh"
    cp -a -- "$src" "$dest"
done
if "$use_system"; then
    sed -i 's|"$HOME/.local/opt/cykler/bin/qs" -c|env QSG_RENDER_LOOP=basic qs -c|' "$HOME/.local/bin/hypr-shell-start"
fi
sed -i 's|file:///home/nanokian/.local/share/icons/hicolor/scalable/apps/nanogram.svg|../modules/dashboard/dash/Nanogram.svg|' "$HOME/.config/quickshell/caelestia/utils/Icons.qml"
printf 'To undo once, run bash %q\n' "$backup/restore.sh"
