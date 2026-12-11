# CachyOS defaults (aliases, done notifications), when cachyos-fish-config is installed
test -f /usr/share/cachyos-fish-config/cachyos-config.fish; and source /usr/share/cachyos-fish-config/cachyos-config.fish

# Hotaru: greeting = one fastfetch (shared with the resize handler in conf.d)
function fish_greeting
    __hotaru_fetch
end

# Starship prompt
if type -q starship
    starship init fish | source
end

# Compact ls: icons + dirs first, but no hidden files / long view
# (overrides the eza -al alias from the CachyOS config above)
alias ls='eza --color=always --group-directories-first --icons=always'
