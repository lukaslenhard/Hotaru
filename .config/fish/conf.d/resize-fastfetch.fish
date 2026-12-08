# Hotaru: exactly one fastfetch per terminal.
# The greeting (config.fish) and the resize handler share __hotaru_fetch, which
# clears screen *and* scrollback first, so a resize never stacks a second copy.
# Resizes are skipped while you have something typed, so input is never lost.
status is-interactive; or return

function __hotaru_fetch
    type -q fastfetch; or return
    printf '\e[H\e[2J\e[3J'
    fastfetch
end

function __resize_fastfetch --on-signal WINCH
    test -z (commandline | string collect); or return
    __hotaru_fetch
    commandline -f repaint
end
