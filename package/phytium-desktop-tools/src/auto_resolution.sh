#!/bin/bash

# check if on the greeter interface
IS_GREETER=$(loginctl show-session $(loginctl | grep 'lightdm' | awk '{print $1}') --property=State | grep -q "active" && echo "yes" || echo "no")
if [[ "$IS_GREETER" != "yes" ]]; then
    exit 0
fi

export DISPLAY=:0
export XAUTHORITY=$HOME/.Xauthority

if [[ ! -e "$XAUTHORITY" ]]; then
    touch "$XAUTHORITY"
fi

xauth add $(xauth -f /var/run/lightdm/root/:0 list)

# check the connection status of the screen
connected_output=$(xrandr --query | grep " connected" | awk '{print $1}')
for output in $connected_output; do
    # set the optimal resolution
    preferred_mode=$(xrandr --query | grep -A 1 "^$output" | tail -n 1 | awk '{print $1}')
    if [ -n "$preferred_mode" ]; then
        echo "Setting $output to $preferred_mode"
        xrandr --output "$output" --mode "$preferred_mode"
    fi
done

