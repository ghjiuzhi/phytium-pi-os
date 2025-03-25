#!/bin/bash
THRESHOLD_TEMP=50
while true;
do
  sleep 30s
  CPU_TEMP=$(cat /sys/class/thermal/thermal_zone0/temp)
  CPU_TEMP_C=$((CPU_TEMP / 1000))
  #echo "$CPU_TEMP_C"
  if [ "$CPU_TEMP_C" -gt "$THRESHOLD_TEMP" ]; then
         #echo "pwm fast"
          echo 24000 > /sys/class/pwm/pwmchip0/pwm1/duty_cycle
  else
         #echo "pwm slow"
          echo 12000 > /sys/class/pwm/pwmchip0/pwm1/duty_cycle
  fi
done
