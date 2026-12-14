<div align="center">

# 蛍 Hotaru

**A firefly-themed CachyOS desktop on Hyprland, where the whole system takes its colours from your wallpaper.**

![Hotaru desktop](.github/screenshots/desktop.jpg)

</div>

Hotaru (蛍, *firefly*) is my own CachyOS edition: Hyprland with a glassy, dark
look, a few small native tools that tie it together, and one palette that runs
through everything: the bar, the launcher, notifications, the terminal,
the prompt, the lock screen, GTK and Qt apps, even btop. Change the
wallpaper and the whole desktop recolours itself.

<div align="center">

![The palette follows the wallpaper](.github/screenshots/palettes.png)

*Same bar, four wallpapers: the accent is picked from the image.*

</div>

## Screenshots

| Launcher | Terminal greeting |
|---|---|
| ![Launcher with apps, calculator, emoji and web tabs](.github/screenshots/launcher.jpg) | ![Terminal with hotaru-fetch](.github/screenshots/terminal.jpg) |
| **Wallpaper picker** | **Workspace overview** |
| ![3D cover-flow wallpaper picker on the folder view](.github/screenshots/wallpaper-picker.jpg) | ![Workspace overview](.github/screenshots/overview.jpg) |
| **Sound flyout** | **Shortcut sheet** (`Super + H`) |
| ![Sound flyout with outputs, inputs and per-app volume](.github/screenshots/flyout-sound.jpg) | ![All shortcuts on one screen](.github/screenshots/shortcuts.jpg) |
| **Hotaru Settings: Appearance** | **Hotaru Settings: Displays** |
| ![Hotaru Settings, Appearance page](.github/screenshots/settings.jpg) | ![Display arrangement, refresh rate and HDR](.github/screenshots/settings-displays.jpg) |
| **Hotaru Settings: Terminal** | **Hotaru Settings: Shortcuts** |
| ![One terminal look for every terminal](.github/screenshots/settings-terminal.jpg) | ![Changeable shortcuts](.github/screenshots/settings-shortcuts.jpg) |
| **Hotaru Hello** | |
| ![Hotaru Hello welcome app](.github/screenshots/hello.jpg) | |

## Features

- **Colours from the wallpaper:** `hotaru-theme` builds a palette from the
  current wallpaper (Material You, via matugen) or from a preset, and writes it
  into every app's config, then live-reloads them. Four hand-made presets:
  Kohaku 琥珀, Sakura 桜, Matcha 抹茶, Ai 藍.
- **Glass:** blurred, translucent panels and popups (Hyprland acrylic blur),
  with a matte, solid bar.
- **Hotaru Settings** (`Super + I`): a small GTK4/libadwaita app to pick the
  palette, colour style, presets, accent, glass on/off and wallpaper, plus a
  searchable list of every shortcut.
- **Hotaru icons:** `hotaru-icons` draws an icon theme in the palette: glass
  tiles with a glyph that glows like a firefly, folders and file types for every
  name Papirus knows, and the logos of your other apps recoloured onto the same
  tile. It is redrawn whenever the palette changes (Settings > Appearance > Icons).
- **Bar flyouts:** click the volume, Bluetooth or network icon for a native
  panel with real switches and sliders: per-app volume, output switching,
  pairing, Wi-Fi with an inline password field, VPNs.
- **Terminal greeting:** `hotaru-fetch` centres the logo and a big 蛍 and spreads
  the system info across the full width of the terminal.
- **Wallpaper picker** (`Super + Shift + W`): a 3D cover flow that opens on
  your folders, each shown as a fanned stack of its pictures; Enter opens one,
  Backspace goes back. The default wallpaper, *star trails over a firefly
  meadow*, comes with Hotaru in `~/Pictures/Wallpapers/Hotaru`; more free
  night-time wallpapers (fireflies, torii, Kyoto lanterns, night sakura, red lanterns
  and shrines) go there too.
- **Control center:** Hotaru Settings is the one place for everything: also
  battery warnings and charge limit, night light (schedule or sunset to
  sunrise), wallpaper slideshow, desktop widgets, touchpad, screenshots and
  recording, and which apps follow the palette.
- **Displays:** drag your screens into place on an arrangement canvas (they
  snap edge to edge), then set resolution, refresh rate, scale, orientation,
  mirroring, per-display FreeSync, HDR, 10-bit and the main display
  (workspaces 1–5). Nothing changes until you press Apply, and it undoes
  itself after 15 seconds unless you keep it. *Identify* shows each
  display's name on that display.
- **Shortcuts you can change:** click any shortcut in Settings > Shortcuts and
  press the new keys (conflicts are caught; Backspace turns one off), or add
  your own that run any command. `Super + H` shows every shortcut on one
  screen, sorted into Apps, Windows, Workspaces, Screenshots and System.
- **Any terminal:** Hotaru finds Alacritty, kitty, foot, Ghostty and Konsole.
  Pick the default and set font, size, weight, opacity, padding, cursor and
  scrollback once in Settings > Terminal (with a preview, live if `vte4` is
  installed): every installed terminal gets the same look and the palette.
- **Screenshots and recording:** `Print` opens a preview card (edit, pin on
  top, open folder, delete); `Super + Shift + R` records a region with a red
  dot and timer in the bar.
- **Workspace overview** (`Super + A`, 3 fingers up): all workspaces with their
  windows; drag windows between them. 3-finger swipes switch workspaces.
- **Wallpaper picker** (`Super + Shift + W`): a 3D cover-flow of your
  wallpapers over a blurred live preview. Browse with arrows, wheel or drag,
  type to search, `Tab` spins to a random one, `Enter` applies it.
- **Desktop widgets:** clock, calendar and system stats on the wallpaper.
- **Launcher** (`Super + Space`, the 蛍 button in the bar): one window with
  tabs for apps, a calculator, emoji and web search.
- **Hotaru Hello:** a welcome app on first login (replaces CachyOS Hello).
- **Gaming:** while a game is open, the power profile switches to performance
  and back afterwards.
- **Hotaru Update** (replaces cachy-update): an icon in the bar shows whether
  updates are waiting; click for the list (repos, AUR, Flatpak, Hotaru), middle-click
  to update. The updater shows Arch news first and cleans up afterwards
  (orphans, `.pacnew` files, package cache, restart after a new kernel).
  Hotaru updates itself in the same run: new commits in this repo are pulled,
  your own settings and palette are kept, and the desktop reloads
  (see [Updates](#updates)).
- **Lock screen** with wallpaper, battery and what's playing; **media flyout**
  with cover art; **dropdown terminal** (`Super + ^`); clipboard history with
  image previews.
- **Everywhere:** VS Code, Zen (Pywalfox) and Discord (Vencord/Vesktop) follow
  the palette too.
- **No F-keys needed:** every shortcut works on a 60 % keyboard.

## Shortcuts

`Super + H` shows all of them, and Settings > Shortcuts changes them. The main ones:

| Keys | Action | Keys | Action |
|---|---|---|---|
| `Super + Return` | Terminal | `Super + I` | Hotaru Settings |
| `Super + Space` | App launcher | `Super + W` | Random wallpaper |
| `Super + R` | Run command | `Super + Shift + W` | Pick wallpaper |
| `Super + Tab` | Window switcher | `Super + V` | Clipboard history |
| `Super + E` | Files | `Super + N` | Notification centre |
| `Super + B` | Browser | `Super + Shift + C` | Colour picker |
| `Super + L` | Lock | `Super + X` | Power menu |
| `Super + Q` | Close window | `Super + F` | Fullscreen |
| `Super + T` | Toggle floating | `Super + S` | Scratchpad |
| `Super + 1…0` | Workspace | `Super + Shift + 1…0` | Move window to workspace |
| `Super + Alt + G` | Next blur style | `Super + Shift + B` | Toggle bar |
| `Super + A` | Workspace overview | `Super + ^` | Dropdown terminal |
| `Print` | Screenshot (region) | `Super + Shift + R` | Record region (again: stop) |

## What's in here

| Path | What |
|---|---|
| `.config/hypr/` | Hyprland (Lua config, split by topic under `ember/`), hypridle, wallpaper and helper scripts |
| `.config/waybar/` | The bar |
| `.config/rofi/` | Launcher, window switcher, clipboard and wallpaper picker |
| `.config/swaync/`, `.config/wlogout/` | Notifications and power menu |
| `.config/alacritty/`, `.config/fish/`, `.config/starship.toml` | Terminal, shell, prompt |
| `.config/opencode/cli.json`, `.config/opencode/themes/` | opencode: default theme with a transparent background (no secrets: `opencode.json` stays untracked) |
| `.config/hotaru/` | Hotaru settings, templates (lock screen, logo) and the `os-release` hook |
| `.config/environment.d/` | Session environment (GTK glass fix) |
| `.local/bin/hotaru-theme` | Palette engine: wallpaper → colours → every app |
| `.local/bin/hotaru-settings` | The settings app |
| `.local/bin/hotaru-identify` | Shows each display's name on it (Settings > Displays > Identify) |
| `.local/bin/hotaru-keys` | The `Super + H` shortcut sheet (also lists shortcuts for Settings) |
| `.local/bin/hotaru-terminal` | Opens the default terminal; writes the terminal settings and palette into every installed terminal |
| `.local/bin/hotaru-flyout`, `hotaru-flyout-open` | Bar flyouts: sound, Bluetooth, network, brightness, battery, media, updates |
| `.local/bin/hotaru-bar`, `hotaru-bar-edit` | Bar settings (theme, top/bottom/left/right, item order) and the edit mode: right-click empty space in the bar, drag the wiggling items |
| `.local/bin/hotaru-launcher`, `hotaru-websearch`, `hotaru-emoji`, `hotaru-launcher-settings`, `hotaru-launcher-power` | App launcher (apps, calculator, emoji, web search, settings pages, power actions) |
| `.local/bin/hotaru-hello` | Welcome app |
| `.local/bin/hotaru-fetch` | Terminal greeting (`HOTARU_FETCH_PRIVATE=1` hides user, host and IP) |
| `.local/bin/hotaru-btop` | Floating btop, opened by clicking the temperatures |
| `.local/bin/hotaru-daemon` | Battery warnings and charge limit, wallpaper slideshow, night light |
| `.local/bin/hotaru-gamemode` | Performance power profile while a game is open |
| `.local/bin/hotaru-lockinfo` | Battery and now-playing lines on the lock screen |
| `.local/bin/hotaru-overview`, `hotaru-widgets` | Workspace overview, desktop widgets |
| `.local/bin/hotaru-icons` | The Hotaru icon theme, drawn in the palette into `~/.local/share/icons/Hotaru`; `--use [theme]` switches the icon theme for GTK, Qt and rofi |
| `.local/bin/hotaru-dock` | App dock at the bottom: magnifies under the pointer, running dots, launch bounce, drag to reorder or remove; keeps room, floats over windows, hides when one covers it or always, or is off (Settings > Desktop) |
| `.local/bin/hotaru-desktop` | Desktop icons for `~/Desktop`: open, drag, drop in, rename, trash (Settings > Desktop) |
| `.local/bin/hotaru-rgb` | RGB lighting (OpenRGB) in the palette colours, per device type (Settings > Lighting) |
| `.local/bin/hotaru-wallpaper` | Animated wallpaper picker (`wallpaper.sh pick`) |
| `.local/bin/hotaru-shot`, `hotaru-shot-popup`, `hotaru-record`, `hotaru-osd` | Screenshots with preview card and pinning, screen recording, volume/brightness OSD |
| `.local/bin/hotaru-update`, `.config/systemd/user/hotaru-update.*` | Update checker (timer), bar icon and updater, also for Hotaru itself |
| `.config/mimeapps.list` | Default apps (PDFs open in Zen, …) |
| `.config/MangoHud/MangoHud.conf` | MangoHud overlay for games (`mangohud %command%`), hidden until `Right Shift + F12` |
| `.local/bin/hotaru-install` | Sets everything up on a fresh install |
| `.config/kde*`, `.config/kwin*`, `.local/share/plasma`, `.config/better-blur-rebuild/` | The older KDE Plasma "Ember" theme, still usable as a second session |
| `.config/Code - OSS/` | VS Code settings (its "Hotaru" colour theme is generated) |

Generated colour files (`colors.css`, `colors.rasi`, `hyprlock.conf`, …) are not
tracked: `hotaru-theme apply` writes them. `kdeglobals` and
`.config/hotaru/settings.json` are tracked but differ per machine; updates keep
your local version of them.

## Install

On a fresh CachyOS (or Arch) install:

```sh
curl -fsSL https://raw.githubusercontent.com/lukaslenhard/hotaru/main/.local/bin/hotaru-install | bash
```

It installs the packages, checks out the dotfiles, sets up the charge-limit
rule and services, and generates all colour files. Safe to re-run.

## Requirements

To do it by hand instead, on CachyOS:

```sh
sudo pacman -S hyprland hyprlock hypridle hyprpolkitagent hyprshot hyprpicker \
    waybar rofi swaync wlogout awww matugen cliphist wl-clipboard \
    alacritty fish starship fastfetch chafa btop pavucontrol bluez-utils \
    hyprsunset grim slurp jq brightnessctl playerctl gpu-screen-recorder satty \
    gtk4-layer-shell python-gobject libadwaita python-pillow python-psutil librsvg \
    noto-fonts-cjk ttf-meslo-nerd
```

To make the system call itself Hotaru (`/etc/os-release`, survives updates):

```sh
sudo install -m 644 ~/.config/hotaru/system/zz-hotaru-os-release.hook /etc/pacman.d/hooks/
```

## How it works

A bare git repo in `~/.dotfiles` with `$HOME` as the work tree, so files stay
where they belong, with no symlinks (`hotaru-install` only does the first
setup). Untracked files are hidden
(`status.showUntrackedFiles no`), so only files you explicitly `add` are tracked.

```fish
dotfiles status
dotfiles add ~/.config/some/file
dotfiles commit -m "message"
dotfiles push
```

`dotfiles` is a fish function (`.config/fish/conf.d/dotfiles.fish`) wrapping
`git --git-dir=$HOME/.dotfiles --work-tree=$HOME`.

### Restore on a new machine

```sh
git clone --bare https://github.com/lukaslenhard/hotaru.git ~/.dotfiles
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dotfiles checkout            # move conflicting files away first if it complains
dotfiles config status.showUntrackedFiles no
hotaru-theme apply           # generate all colour files
```

Then log in to the Hyprland session.

### Updates

Hotaru Update (the icon in the bar) treats new commits in this repo like package
updates: they show up next to repo, AUR and Flatpak updates and are applied in
the same run. Applying them:

- pulls the new commits (a local commit you haven't pushed yet is kept on top);
- keeps your own version of per-machine files: `.config/hotaru/*.json`,
  `kdeglobals` and the generated colour files;
- backs up a file the update adds that you already had, to
  `~/.local/state/hotaru-update/replaced/`;
- stops without changing anything if you edited a file the update also changes;
- regenerates the palette, reloads Hyprland, the bar and notifications, and
  restarts changed Hotaru tools, systemd units and the pacman hook.

Turn it off in Hotaru Settings → Updates → *Include Hotaru updates*.

## Credits

Wallpapers in the screenshots, from Wikimedia Commons:

- Default wallpaper, star trails over a firefly meadow (`star-trails-valley.jpg`, shipped with Hotaru): [*Fireflies and Star Trails at Wilkes Ecology Preserve, Summer 2025*](https://commons.wikimedia.org/wiki/File:Fireflies-and-Star-Trails-at-Wilkes-Ecology-Preserve-Summer-2025.jpg) by Tyler Savitski, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)
- Night sakura and train: [*Itabu-Station illumination Cherry-Blossoms*](https://commons.wikimedia.org/wiki/File:Itabu-Station_illumination_Cherry-Blossoms.jpg) by MaedaAkihiko, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)
- Milky Way: [*Milky Way - View from Mt. Chōgatake*](https://commons.wikimedia.org/wiki/File:Milky_Way_-_View_from_Mt._Ch%C5%8Dgatake_-_29_July_2012.jpg) by Daisuke Tashiro, [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0)
- Fireflies: [*Lupines and Fireflies No. 4*](https://commons.wikimedia.org/wiki/File:Lupines_and_Fireflies_No._4_(14505155544).jpg) by Mike Lewinski, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0)
- Torii in the sea: [*Kamiiso no Torii at night*](https://commons.wikimedia.org/wiki/File:Kamiiso_no_Torii_at_night.jpg) by Benlisquare, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)

The screenshots contain these images and are shared under the same licences.
Built on [CachyOS](https://cachyos.org) and [Hyprland](https://hyprland.org).
