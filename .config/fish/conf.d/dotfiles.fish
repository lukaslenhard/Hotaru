# `dotfiles` = git for the bare dotfiles repo in ~/.dotfiles (work tree: $HOME)
function dotfiles --wraps git --description 'git for ~/.dotfiles'
    git --git-dir=$HOME/.dotfiles --work-tree=$HOME $argv
end
