if [[ -z "$DISPLAY" && "$(tty)" == "/dev/tty1" ]]; then
    # set Wayland enviroment
    export XDG_SESSION_TYPE=wayland
    export WAYLAND_DISPLAY=wayland-0
    export XDG_RUNTIME_DIR=/run/user/$(id -u)

    mkdir -p $XDG_RUNTIME_DIR
    chmod 700 $XDG_RUNTIME_DIR

    weston --tty=1 &
fi
