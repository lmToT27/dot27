#!/usr/bin/env bash
set -euo pipefail

# Read the same exported accent as Quickshell, including wallpaper cache hits.
accent='#7aa2f7'
colors_file="$HOME/.local/state/my_theme/colors.css"
if [[ -r $colors_file ]]; then
    colors=$(<"$colors_file")
    if [[ $colors =~ @define-color[[:space:]]+accent[[:space:]]+(#[0-9a-fA-F]{6})\; ]]; then
        accent=${BASH_REMATCH[1]}
    fi
fi

# Read the output terminal, not stdin: this also works when piping input in.
terminal_columns=${COLUMNS:-80}
if [[ -t 1 ]]; then
    read -r terminal_rows measured_columns < <(stty size <&1 2>/dev/null) || true
    if [[ ${measured_columns:-} =~ ^[1-9][0-9]*$ ]]; then
        terminal_columns=$measured_columns
    fi
fi
[[ $terminal_columns =~ ^[1-9][0-9]*$ ]] || terminal_columns=80

# Match Fastfetch's laptop battery status. Percentage colors are handled by
# Fastfetch itself; only the charging/discharging text needs a status color.
status_color=default
for battery in /sys/class/power_supply/*; do
    [[ -r $battery/type && $(<"$battery/type") == Battery && -r $battery/status ]] || continue
    status=$(<"$battery/status")
    capacity=100
    if [[ -r $battery/capacity ]]; then
        capacity=$(<"$battery/capacity")
        [[ $capacity =~ ^[0-9]+$ ]] || capacity=100
    fi
    case $status in
        Charging|Full) status_color='#9ece6a' ;;
        Discharging)
            if (( capacity <= 20 )); then status_color='#f7768e'
            else status_color='#e0af68'; fi
            ;;
        'Not charging') status_color='#e0af68' ;;
    esac
    break
done

# Build an in-memory config: recent Fastfetch versions no longer accept module
# format flags. One jq pass keeps layout variants tied to the same module list.
# Use 92 columns for two columns; reserve 36 for the logo and its gutter.
config=$(jq --argjson cols "$terminal_columns" --arg accent "$accent" \
    --rawfile logo "$HOME/dot27/dotfiles/fastfetch/logo.txt" \
    --arg statusColor "$status_color" '
    .logo.color["1"] = $accent |
    .display.color.keys = $accent |
    (if $cols >= 92 then 36 else 0 end) as $logoWidth |
    ([$cols - $logoWidth - 11, 1] | max) as $valueWidth |
    .logo.position = (if $cols >= 92 then "left" else "top" end) |
    .logo.padding.top = (if $cols >= 92 then 1 else 0 end) |
    .logo.padding.right = (if $cols >= 92 then 4 else 0 end) |
    (if $cols < 48 then
        .logo.type = "data" | .logo.source = "$1\u001b[3mdot27\u001b[23m\n\n"
     elif $cols < 92 then
        .logo.type = "data" | .logo.source = ($logo + "\n")
     else . end) |
    .modules |= map(
        if type == "object" then
            if .type == "cpu" or .type == "os" then
                .format = ("{name:-" + ($valueWidth | tostring) + "}")
            elif .type == "memory" and $cols < 48 then
                .format = (if $cols < 32 then "{percentage} used" else "{used} ({percentage})" end)
            elif .type == "disk" and $cols < 48 then
                .format = "{size-percentage} used"
            elif .type == "wm" and $cols < 48 then
                .format = ("{pretty-name:-" + ($valueWidth | tostring) + "}")
            elif .type == "battery" then
                .format = ("{capacity} · {#" + $statusColor + "}{status:-" +
                    ([$valueWidth - 8, 1] | max | tostring) + "}{#}")
            else . end
        else . end
    )
' "$HOME/dot27/dotfiles/fastfetch/config.jsonc")
exec fastfetch --config - "$@" <<< "$config"
