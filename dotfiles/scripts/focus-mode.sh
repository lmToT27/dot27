#!/usr/bin/env bash
set -euo pipefail

# Keep this path in sync with niri/config.kdl and FocusModeState.qml.
# A persistent include lets niri and Quickshell recover the same state on restart.
state_dir="$HOME/.local/state/dot27"
state_file="$state_dir/focus-mode.kdl"
mkdir -p "$state_dir"
exec 9>"$state_dir/focus-mode.lock"
flock -x 9

enabled=false
if [[ -f $state_file ]]; then
    IFS= read -r first_line < "$state_file" || true
    [[ $first_line == '// dot27-focus-enabled' ]] && enabled=true
fi

case ${1:-} in
    --init)
        [[ -f $state_file && $enabled == false ]] && exit 0
        ;;
    --refresh)
        [[ $enabled == false ]] && exit 0
        ;;
    '')
        if [[ $enabled == true ]]; then enabled=false; else enabled=true; fi
        ;;
    *) printf 'Usage: focus-mode.sh [--init|--refresh]\n' >&2; exit 2 ;;
esac

temporary=$(mktemp "$state_dir/.focus-mode.XXXXXX")
trap 'rm -f "$temporary"' EXIT
if [[ $enabled == false ]]; then
    printf '// dot27-focus-disabled\n' > "$temporary"
else
    # Same exported accent and fallback as Quickshell's Theme singleton.
    accent='#7aa2f7'
    colors_file="$HOME/.local/state/my_theme/colors.css"
    if [[ -r $colors_file ]]; then
        colors=$(<"$colors_file")
        if [[ $colors =~ @define-color[[:space:]]+accent[[:space:]]+(#[0-9a-fA-F]{6})\; ]]; then
            accent=${BASH_REMATCH[1]}
        fi
    fi
    cat > "$temporary" <<KDL
// dot27-focus-enabled
layout {
    gaps 2
}
animations {
    on
    slowdown 1.0
    window-open {
        duration-ms 100
        curve "ease-out-quad"
        custom-shader r"
            vec4 open_color(vec3 coords_geo, vec3 size_geo) {
                vec3 coords_tex = niri_geo_to_tex * coords_geo;
                return texture2D(niri_tex, coords_tex.st) * niri_clamped_progress;
            }
        "
    }
    window-close {
        duration-ms 100
        curve "ease-out-quad"
        custom-shader r"
            vec4 close_color(vec3 coords_geo, vec3 size_geo) {
                vec3 coords_tex = niri_geo_to_tex * coords_geo;
                return texture2D(niri_tex, coords_tex.st) * (1.0 - niri_clamped_progress);
            }
        "
    }
    horizontal-view-movement { duration-ms 120; curve "ease-out-quad"; }
    window-movement { duration-ms 120; curve "ease-out-quad"; }
    window-resize { duration-ms 120; curve "ease-out-quad"; }
    workspace-switch { duration-ms 140; curve "ease-out-quad"; }
    overview-open-close { duration-ms 140; curve "ease-out-quad"; }
    config-notification-open-close { duration-ms 100; curve "ease-out-quad"; }
    exit-confirmation-open-close { duration-ms 100; curve "ease-out-quad"; }
    screenshot-ui-open { duration-ms 100; curve "ease-out-quad"; }
    recent-windows-close { duration-ms 100; curve "ease-out-quad"; }
}
window-rule {
    opacity 1.0
    geometry-corner-radius 8
    clip-to-geometry true
    draw-border-with-background false
    focus-ring { off; }
    border {
        on
        width 2
        active-color "$accent"
        inactive-color "${accent}55"
    }
    shadow { off; }
    background-effect {
        blur false
        xray false
    }
}
KDL
fi

# Publish only a complete, valid file; niri reloads the include automatically.
niri validate -c "$temporary" >/dev/null 2>&1
if [[ -f $state_file ]] && cmp -s "$temporary" "$state_file"; then
    exit 0
fi
mv -f "$temporary" "$state_file"
