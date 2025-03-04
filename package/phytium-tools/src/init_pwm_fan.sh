#!/bin/bash
#fan
echo 1 > /sys/class/pwm/pwmchip0/export
cd /sys/class/pwm/pwmchip0/pwm1/
echo 25000 > period
# echo 15000 > duty_cycle #fan slow
echo 24000 > duty_cycle #fan fast
echo normal > polarity
echo 1 > enable
. /usr/bin/pwm_fan.sh &
