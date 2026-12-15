<div align="center">

# 蛍 Hotaru

A CachyOS desktop on Hyprland that takes its colours from your wallpaper.

![Hotaru desktop](.github/screenshots/desktop.jpg)

</div>

Hotaru is my CachyOS setup: Hyprland, a set of small tools I wrote to tie it
together, and one palette shared by the bar, launcher, notifications, terminal,
lock screen, GTK and Qt apps. Change the wallpaper and everything recolours.

![The same desktop on four wallpapers](.github/screenshots/colours.jpg)

## Screenshots

| | |
|---|---|
| ![Launcher](.github/screenshots/launcher.jpg) | ![Terminal](.github/screenshots/terminal.jpg) |
| ![Wallpaper picker](.github/screenshots/wallpaper-picker.jpg) | ![Workspace overview](.github/screenshots/overview.jpg) |
| ![Sound flyout](.github/screenshots/flyout-sound.jpg) | ![Shortcut sheet](.github/screenshots/shortcuts.jpg) |
| ![Settings: Appearance](.github/screenshots/settings.jpg) | ![Settings: Displays](.github/screenshots/settings-displays.jpg) |
| ![Settings: Terminal](.github/screenshots/settings-terminal.jpg) | ![Settings: Shortcuts](.github/screenshots/settings-shortcuts.jpg) |
| ![Hotaru Hello](.github/screenshots/hello.jpg) | |

## Theming

Pick a wallpaper and Hotaru builds a palette from it (matugen / Material You),
then writes it everywhere and reloads what's running, so nothing needs a restart:

- Hyprland borders, glow and the blur tint
- bar, notifications, launcher, flyouts, power menu and lock screen
- GTK 3, GTK 4 / libadwaita and Qt / KDE apps
- Alacritty, kitty, foot, Ghostty and Konsole, plus the prompt and the fetch logo
- VS Code, Zen (via Pywalfox) and Discord
- your RGB lighting (see below)

Nine scheme styles (tonal spot, vibrant, expressive, fidelity, monochrome, …)
or a fixed preset if you'd rather keep one look.

![App themes in Hotaru Settings](.github/screenshots/settings-apps.jpg)

## Lighting

Hotaru drives your RGB through OpenRGB and keeps it in the theme's colours.
Change the wallpaper and the new colours sweep across the PC as a wave, from
the RAM through the mainboard to the graphics card.

- **Presets:** Fireflies, Aurora, Calm, Static, Rainbow, or your own
- **Effects:** static, breathing, flow, wave, cycle, fireflies, rainbow
- **Per device:** accent, secondary, tertiary or a custom colour for RAM, GPU,
  mainboard, keyboard and so on, with a "vivid" boost because LEDs wash out
  pale colours
- **Safe by default:** devices on the mainboard's SMBus (RAM, many GPUs) get one
  steady colour unless you opt in to animations

Everything is set up in Hotaru Settings → Lighting.

![Lighting in Hotaru Settings](.github/screenshots/settings-lighting.jpg)

## More

- **Hotaru Settings** (`Super + I`): palette, glass, wallpaper, bar, dock,
  displays, shortcuts, terminals, power, night light and more in one app.
- **Glass:** blurred, translucent panels, with an optional liquid-glass edge.
- **Bar** with native flyouts for sound, Bluetooth, network and media. Right-click
  empty space to rearrange it.
- **Launcher** (`Super + Space`): apps, calculator, emoji and web search.
- **Wallpaper picker** (`Super + Shift + W`): a cover flow grouped by folder.
- **Workspace overview** (`Super + A` or a 3-finger swipe up), with drag and drop
  between workspaces.
- **Displays:** arrange screens, set refresh rate, scale, VRR and HDR. Changes
  revert after 15 seconds unless you keep them.
- **Shortcuts** can be changed in Settings; `Super + H` lists them all.
- **Terminals:** one font, opacity and palette for Alacritty, kitty, foot,
  Ghostty and Konsole.
- **Dock, desktop icons and widgets:** clock, calendar, system stats, now playing,
  live Home Assistant cards and widgets that show any command's output, arranged
  and resized on a grid with Edit desktop. Plus a palette-drawn icon theme.
- **Screenshots and recording** with a preview card, plus a lock screen, clipboard
  history and a dropdown terminal (`Super + ^`).
- **Hotaru Update:** repo, AUR, Flatpak and Hotaru updates in one place.
- **Gaming:** the performance power profile switches on while a game runs.

## Shortcuts

| Keys | Action | Keys | Action |
|---|---|---|---|
| `Super + Return` | Terminal | `Super + I` | Settings |
| `Super + Space` | Launcher | `Super + H` | All shortcuts |
| `Super + E` | Files | `Super + V` | Clipboard history |
| `Super + B` | Browser | `Super + N` | Notifications |
| `Super + Q` | Close window | `Super + L` | Lock |
| `Super + F` | Fullscreen | `Super + X` | Power menu |
| `Super + A` | Overview | `Super + Shift + W` | Pick wallpaper |
| `Super + 1…0` | Workspace | `Super + Shift + 1…0` | Move window there |
| `Print` | Screenshot | `Super + Shift + R` | Record region |

## Install

On a fresh CachyOS or Arch install:

```sh
curl -fsSL https://raw.githubusercontent.com/lukaslenhard/hotaru/main/.local/bin/hotaru-install | bash
```

This installs the packages, checks out the dotfiles, sets up the services and
generates the colour files. It's safe to run again. Then log in to the Hyprland
session.

### By hand

The dotfiles are a bare git repo in `~/.dotfiles` with `$HOME` as the work tree.

```sh
git clone --bare https://github.com/lukaslenhard/hotaru.git ~/.dotfiles
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dotfiles checkout
dotfiles config status.showUntrackedFiles no
hotaru-theme apply
```

Generated colour files aren't tracked; `hotaru-theme apply` writes them.

## Updates

New commits in this repo show up in Hotaru Update next to package updates.
Applying them keeps your per-machine settings and local commits, and stops
without changing anything if an update would overwrite a file you edited. Turn it
off in Settings → Updates.

## Credits

Built on [CachyOS](https://cachyos.org) and [Hyprland](https://hyprland.org).

Wallpapers shown in the screenshots, from Wikimedia Commons:

- [*Fireflies and Star Trails at Wilkes Ecology Preserve, Summer 2025*](https://commons.wikimedia.org/wiki/File:Fireflies-and-Star-Trails-at-Wilkes-Ecology-Preserve-Summer-2025.jpg) by Tyler Savitski, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) (the default wallpaper)
- [*Itabu-Station illumination Cherry-Blossoms*](https://commons.wikimedia.org/wiki/File:Itabu-Station_illumination_Cherry-Blossoms.jpg) by MaedaAkihiko, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)
- [*Milky Way - View from Mt. Chōgatake*](https://commons.wikimedia.org/wiki/File:Milky_Way_-_View_from_Mt._Ch%C5%8Dgatake_-_29_July_2012.jpg) by Daisuke Tashiro, [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0)
- [*Lupines and Fireflies No. 4*](https://commons.wikimedia.org/wiki/File:Lupines_and_Fireflies_No._4_(14505155544).jpg) by Mike Lewinski, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0)
- [*Kamiiso no Torii at night*](https://commons.wikimedia.org/wiki/File:Kamiiso_no_Torii_at_night.jpg) by Benlisquare, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)

The screenshots contain these images and are shared under the same licences.
