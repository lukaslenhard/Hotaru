source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# Starship prompt
if type -q starship
    starship init fish | source
end

# Compact ls: icons + dirs first, but no hidden files / long view
# (overrides the eza -al alias from the CachyOS config above)
alias ls='eza --color=always --group-directories-first --icons=always'
