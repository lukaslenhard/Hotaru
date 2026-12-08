# Hotaru 蛍: use the prompt recoloured by hotaru-theme (falls back to ~/.config/starship.toml)
if test -f $HOME/.cache/hotaru/starship.toml
    set -gx STARSHIP_CONFIG $HOME/.cache/hotaru/starship.toml
end
