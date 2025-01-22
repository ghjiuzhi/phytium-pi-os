#!/bin/bash

# Phytium phytiumpi script for automatically switching the sound output device.
#
# Copyright (c) 2024 Phytium Technology Co., Ltd.


FLAG=true

while true; do

	HEADPHONE_AVAILABLE="$(pactl list cards | grep -oP '\[Out\] Headphones:.*?\b available\b' | grep -o 'not')"
	if pgrep -x pulseaudio > /dev/null; then
		if [ -z "$HEADPHONE_AVAILABLE" ]; then
			pactl set-card-profile 1 HiFi
			if [ "$FLAG" == true ]; then
				pacmd update-sink-proplist alsa_output.platform-sound.HiFi__hw_phytiumpe220xi2_0__sink device.description=Headphone
				pacmd set-default-sink alsa_output.platform-sound.HiFi__hw_phytiumpe220xi2_0__sink

				FLAG=false
			fi

		elif [ -n "$HEADPHONE_AVAILABLE" ] && [ "$FLAG" == false ]; then
			FLAG=true
		fi
	fi
	sleep 1

done
