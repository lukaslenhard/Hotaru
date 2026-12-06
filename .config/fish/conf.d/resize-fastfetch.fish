# Clear the screen and re-run fastfetch whenever the terminal is resized.
# Skipped while you have something typed on the command line, so input is never lost.
status is-interactive; or return

function __resize_fastfetch --on-signal WINCH
    test -z (commandline | string collect); or return
    type -q fastfetch; or return
    clear
    fastfetch
    commandline -f repaint
end
