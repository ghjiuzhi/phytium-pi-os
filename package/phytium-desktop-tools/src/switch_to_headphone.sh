#!/bin/bash

# Phytium phytiumpi script for automatically switching the sound output device.
#
# Copyright (c) 2024 Phytium Technology Co., Ltd.


while true; do

	FLAG="$(pactl list sinks | grep -oP '\[Out\] Headphones:.*?\bnot available\b' | grep -o 'not available')"
	if pgrep -x pulseaudio > /dev/null
	then
		if [ -z "$FLAG" ]; then
			pacmd set-default-sink 1
		fi
	fi
	sleep 2

done
