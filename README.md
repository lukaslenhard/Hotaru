# dotfiles

My CachyOS + KDE Plasma setup, themed around **Ember**: a warm, dark amber palette
used across the desktop, the terminal and the prompt.

| Colour | Hex | Used for |
|---|---|---|
| Background | `#0B0A0F` | terminal background |
| Surface | `#1E1C24` | panels, prompt pills |
| Foreground | `#E6DFCB` | text |
| Amber | `#D0A06A` | accent, cursor, focus, selection |
| Red / Green / Gold | `#D0685A` / `#9DB07A` / `#E0B050` | errors, success, warnings |

## What's in here

| Path | What |
|---|---|
| `.local/share/plasma/look-and-feel/Ember` | Global theme (ties everything together) |
| `.local/share/plasma/desktoptheme/Ember` | Plasma style: panels, widgets, dialogs |
| `.local/share/aurorae/themes/Ember` | Window decorations |
| `.local/share/color-schemes/Ember.colors` | KDE colour scheme |
| `.config/kdeglobals`, `kwinrc`, `kwinrulesrc`, `kdedefaults/` | KDE / KWin settings (blur, rules, defaults) |
| `.config/gtk-3.0/settings.ini` | GTK apps |
| `.config/alacritty/alacritty.toml` | Terminal: Ember colours, transparency + blur |
| `.config/xdg-terminals.list` | Alacritty as default terminal |
| `.config/fish/` | Shell config, `dotfiles` helper, fastfetch resize hook |
| `.config/starship.toml` | Two-line Ember "pill" prompt |
| `.config/fastfetch/` | fastfetch with a 3D CachyOS logo (`make-3d-logo.py` renders it) |
| `.config/Code - OSS/User/settings.json` | VS Code (OSS) settings |
| `.config/Code - OSS/ember-theme/` | Ember VS Code theme (UI + syntax), local extension |
| `.bashrc`, `.zshrc` | Fallback shells |

### Prompt

```
╭─  ~/projects/foo    main !1   1.90   3s            ✘ 1   21:42
╰─❯
```

Amber pill = path, dark pill = git (only inside repos), language versions only
inside projects, command duration over 2s; exit code, user@host (SSH/root only)
and time on the right.

## Requirements

```sh
sudo pacman -S alacritty fish starship eza fastfetch chafa xdg-terminal-exec
yay -S kwin-effects-better-blur-dx
```

Plus any Nerd Font for the icons (font fallback is enough; the terminal itself
uses `monospace`).

## How it works

A bare git repo in `~/.dotfiles` with `$HOME` as the work tree, so files stay
where they belong: no symlinks, no install script. Untracked files are hidden
(`status.showUntrackedFiles no`), so only files you explicitly `add` are tracked.

### Daily use (fish)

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
git clone --bare <repo-url> ~/.dotfiles
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dotfiles checkout            # move conflicting files away first if it complains
dotfiles config status.showUntrackedFiles no
```

Install the VS Code theme with `python3 ~/.config/Code\ -\ OSS/ember-theme/install.py`.

Then log out and back in, and pick **Ember** under
*System Settings → Colours & Themes → Global Theme*.
