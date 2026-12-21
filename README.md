# dot27

A NixOS + [niri](https://github.com/YaLTeR/niri) + [Quickshell](https://quickshell.outfoxxed.me/)
desktop shell — replaces rofi/waybar/swaync-style ad-hoc scripts with a set of
panels/pills sharing one "Fluid" design language. See `CLAUDE.md` for the
design conventions if you're editing `dotfiles/quickshell`.

## Preview

![Preview](screenshots/preview.gif)

## Screenshots

![Desktop](screenshots/desktop.png)

| Control Center | Notification Center | App Launcher |
|---|---|---|
| ![Control Center](screenshots/control-center.png) | ![Notification Center](screenshots/notification-center.png) | ![App Launcher](screenshots/app-launcher.png) |

## Keybindings

**Apps**

| Key | Action |
|---|---|
| `Mod+T` | Terminal (kitty) |
| `Mod+W` | Browser (Brave) |
| `Mod+E` | File manager (Thunar) |
| `Mod+S` | Spotify |
| `Mod+Return` | App Launcher — search apps + system commands |

**Panels**

| Key | Action |
|---|---|
| `Mod+M` | Control Center |
| `Mod+N` | Notification Center |
| `Mod+J` | Hide/show the topbar |
| `Mod+Tab` | Niri overview |
| `Mod+V` | Clipboard history |
| `Mod+Shift+V` | Wipe clipboard history |
| `Mod+Period` | Emoji picker |
| `Mod+Grave` | Quick Note — standalone note app (see below) |

**Screenshot / recording / lock**

| Key | Action |
|---|---|
| `Mod+Shift+S` | Screenshot region |
| `Mod+Shift+R` | Toggle screen recorder |
| `Mod+L` | Lock screen |

**Windows**

| Key | Action |
|---|---|
| `Mod+Q` | Close window |
| `Mod+F` | Toggle floating |
| `Mod+Ctrl+F` | Toggle focus mode |
| `Mod+Shift+F` | Fullscreen |
| `Mod+Left` / `Mod+Right` | Focus column left/right |
| `Mod+Shift+Left` / `Mod+Shift+Right` | Move column left/right |
| `Mod+Up` / `Mod+Down` | Focus workspace up/down |
| `Mod+Shift+Up` / `Mod+Shift+Down` | Move column to workspace up/down |
| `Mod+Minus` / `Mod+Equal` | Shrink/grow column width |

**Media, volume, brightness** (work even while the screen is locked)

| Key | Action |
|---|---|
| Volume Up / Down / Mute | Adjust volume, flashes the OSD |
| Mic Mute (or `Mod+I`) | Toggle microphone mute |
| Brightness Up / Down | Adjust brightness, flashes the OSD |
| Play/Pause, Stop, Next, Prev | Media player control |

**Session**

| Key | Action |
|---|---|
| `Mod+Shift+E` | Quit niri (ends the session) |

## Usage

- **Fastfetch** (`fastfetch` in zsh) shows a compact, slanted `dot27` wordmark
  with OS, desktop, CPU, RAM, root disk usage, battery percentage/charging status,
  uptime, and current local time (`HH:mm:ss`). Logo and labels use the
  current theme accent. Battery level/status and RAM/disk usage percentages use
  green/yellow/red status colors; other values use distinct RGB colors from
  the Tokyo Night palette.
  RAM thresholds are 60/85% used, disk thresholds 70/90% used, and battery
  thresholds 50/20% remaining. Charging/full is green; discharging is yellow
  (red at 20% or below).
  Layout adapts on each run: two columns at 92+ terminal columns, logo above
  the details at 48–91, and a small wordmark with compact values below 48.
  Open a new terminal after updating, or run `~/.local/bin/fastfetch-theme.sh`
  from an existing shell. Battery information is omitted on machines without one.
  It also runs once when opening an interactive terminal, tab or split, without
  clearing the screen. Running `fastfetch` manually never clears the screen.
- **Focus mode** (`Super+Ctrl+F`) hides the topbar and releases its reserved
  space, sets all niri window opacities to 100%, uses simple 100–140ms compositor
  animations (a short fade for opening/closing), disables blur and window shadows,
  and uses 8px window corners with 2px gaps and borders (theme accent
  for the active window, the same accent at reduced opacity for others).
  Borders follow theme/wallpaper changes live. Shared shell animations run in
  90–140ms, with 6–12px corner radii and no bounce on picker popups.
  Toggle again to restore the normal config and previous topbar
  visibility. The mode persists across shell/session restarts in
  `~/.local/state/dot27/focus-mode.kdl`; this generated include takes precedence
  over local appearance overrides while enabled. Application-drawn transparency
  and decorations remain controlled by the application itself.
- **App Launcher** (`Mod+Return`) searches installed apps and a set of system
  commands in one list: wallpaper/theme pickers, panel toggles, screenshot,
  noise suppression, and power actions (Lock, Sleep, Hibernate, Log Out,
  Reboot, Power Off).
- **Changing wallpaper** (App Launcher → "Choose Wallpaper", or
  `~/.local/bin/changewallpaper.sh <path>`) re-derives an accent color from
  the image and applies it live across the topbar, rofi, the zsh prompt, and
  the hyprlock screen — no restart needed.
- **Control Center** (`Mod+M`) has WiFi/Bluetooth toggles, a focus timer,
  weather/system stats, media controls, volume/brightness sliders, power
  profile switching, and Lock/Log Out/Reboot/Power Off.
- **Notification Center** (`Mod+N`) keeps notification history; "Clear All"
  dismisses everything at once.
- **Quick Note** (`Mod+Grave`) is a standalone note app (`dotfiles/quicknote/`)
  — deliberately *not* a quickshell panel, since quickshell can't host a
  `WebEngineView` without crashing (see the file's own comments). Plain
  Markdown editing with an Edit/Preview toggle (`Ctrl+E`); Preview renders
  Markdown and any `$inline$`/`$$block$$` math via a vendored KaTeX, matching
  the current wallpaper theme. Content persists across restarts via
  `Qt.labs.settings`; closing is just niri's normal `Mod+Q`, no custom
  hide/toggle logic — repeat `Mod+Grave` presses focus the existing window
  instead of spawning duplicates.
- **Lock screen**: typing with Caps Lock on shows an accent-colored border
  around the password field instead of the usual dim outline.

## Layout

This repo only holds the **shared, machine-agnostic** half of the setup:

```
flake.nix        # standalone flake, exposes homeManagerModules.default
dot27_home.nix   # home-manager module: packages, program configs, dotfiles symlinks
dotfiles/        # niri, quickshell, quicknote, nvim, kitty, zsh, scripts, hyprlock, rofi, cava configs
etc-nixos/*.example  # templates for the personal half, see below
```

The **personal, per-machine** half — NixOS user account, hardware config, git
identity, timezone, GPU driver settings, your own extra packages — lives
outside git entirely, at `/etc/nixos/`:

```
/etc/nixos/flake.nix      # the flake actually built; depends on this repo
                           # (path input "dot27") for homeManagerModules.default
/etc/nixos/configuration.nix
/etc/nixos/hardware-configuration.nix
/etc/nixos/home.nix       # your own packages/git identity, imported alongside
                           # this repo's home-manager module
```

A third, lighter-weight spot for per-machine tweaks is `~/override/` — a plain
directory (created by `install.sh`) that sits next to `~/dot27`, outside git,
for small untracked overrides that don't warrant a NixOS module (see
"Overriding niri keybinds/rules" below).

`nixos-rebuild switch` defaults to `/etc/nixos`, so once set up you just run
`sudo nix flake update dot27 --flake /etc/nixos && sudo nixos-rebuild switch`
from anywhere (aliased to `rebuild-os` — see `dotfiles/zsh/zshrc_custom.zsh`).
The `nix flake update dot27` part matters: `/etc/nixos/flake.lock`
pins this repo's input by content hash the same as any remote flake input, so
a plain `nixos-rebuild switch` silently keeps building whatever `~/dot27`
looked like the last time the lock was written, even after further edits or a
`git pull`. (`nixos-rebuild switch --update-input dot27` used to do this in
one step, but that flag is now a deprecated alias for `nix flake update`.)

## First-time setup

```
git clone https://github.com/lmToT27/dot27.git ~/dot27
cd ~/dot27
./install.sh
```

`install.sh` asks for your Linux username, full name, and git identity, then
generates `/etc/nixos/{configuration,home,flake}.nix` from the `etc-nixos/*.example`
templates with those values filled in. It's safe to re-run: files it already
generated (marked with a `# Generated by dot27 install.sh` comment) are left
alone; anything else already at those paths (e.g. the stock NixOS-installer
default) gets backed up to `<file>.orig-<timestamp>` before being replaced.
It also regenerates `hardware-configuration.nix` for the current machine every
run, and clones the SDDM theme into `./sddm` (gitignored).

It does **not** run `nixos-rebuild` itself — review the printed checklist
(GPU driver section, timezone/locale, `~/.face.icon`) and run it yourself:

```
sudo nix flake update dot27 --flake /etc/nixos
sudo nixos-rebuild switch
```

## Updating

Pull the latest shared dotfiles, then rebuild with `nix flake update dot27` so
the pinned copy in `/etc/nixos/flake.lock` actually gets refreshed:

```
cd ~/dot27
git pull
rebuild-os
```

`rebuild-os` is just the `sudo nix flake update dot27 --flake /etc/nixos &&
sudo nixos-rebuild switch` pair above, aliased in `dotfiles/zsh/zshrc_custom.zsh`.

This applies to any edit under `~/dot27`, not just a `git pull` — the lock
only moves when you explicitly tell it to.

To bump `nixpkgs`/`home-manager`/`spicetify-nix` to their latest upstream
revisions:

```
cd /etc/nixos
sudo nix flake update          # all inputs
sudo nix flake update nixpkgs  # just one
sudo nixos-rebuild switch
```

## Adding your own packages

Edit `/etc/nixos/home.nix` — it's a normal home-manager module, merged
alongside this repo's `dot27_home.nix` (home-manager concatenates `home.packages`
from every imported module automatically):

```nix
home.packages = with pkgs; [
  kaggle
  visidata
  ruff
  discord   # whatever you want
  (python3.withPackages (ps: with ps; [
    debugpy pygobject3 pip requests numpy pandas
    ortools matplotlib seaborn
  ]))
];
```

**One caveat**: only one `python3.withPackages (...)` derivation can exist in
the whole system without a `bin/python3` collision at build time. If you want
more Python libraries, add them *inside* the existing `python3.withPackages`
call in `/etc/nixos/home.nix` — don't declare a second one.

Changes here never touch git — this repo stays identical for every machine
that uses it.

## Overriding niri keybinds/rules

Create `~/override/niri-local.kdl` (see `dotfiles/niri/niri-local.kdl.example`
for the format) — niri includes it automatically if present:

```kdl
binds {
    Mod+T { spawn "alacritty"; }
}

window-rule {
    match app-id=r"^org\.telegram\.desktop$"
    open-on-workspace "chat"
}
```

Binds here override the same key from `dotfiles/niri/binds.kdl`; window rules
are added alongside the existing ones. The file is optional — niri just logs
a warning if it's missing — and niri live-reloads it on save, no rebuild or
`niri msg` needed. It lives in `~/override/`, a sibling directory of `~/dot27`
(created by `install.sh`), not under `~/.config/niri`, since that whole
directory is a symlink into this repo. `~/override/` is the general home for
this kind of untracked, per-machine dotfile override — not just niri's.
