function logout --description "Gracefully logout from the current graphical desktop session"
    if command -v uwsm &>/dev/null && test -n "$UWSM_WAIT_VARNAMES"
        uwsm stop
    else
        hyprctl dispatch exit
    end
end
