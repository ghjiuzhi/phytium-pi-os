#!/bin/bash
#  dd_and_checkMD5.sh - To dd sdcard.img into the disk and verify the MD5 valuses that
#  ensure sdcard.img is correctly written into the disk.
#  dd_and_checkMD5.sh is suitable for the phytiumpi file system compiled from Phytium-Pi-OS and phytium-linux-buildroot.
#  phytium-linux-buildroot Repository address: https://gitlab.phytium.com.cn/embedded/linux/phytium-linux-buildroot.
#  Phytium-Pi-OS Repository address: https://gitlab.phytium.com.cn/embedded/linux/phytiumpios.

usage() {
	echo "Usage: sudo ./board/phytium/dd_and_checkMD5.sh [Disk_name] [Type_of_file_system]"
	echo "  Disk_name: the disk you want to dd to. Such as /dev/sdb"
	echo "  Type_of_file_system:"
	echo "		desktop: phytium_xxx_desktop_defconfig from phytium-linux-buildroot or Phytium-Pi-OS"		
	echo "		no_desktop: phytium_defconfig from Phytium-Pi-OS"
	echo "		busybox: phytium_defconfig from phytium-linux-buildroot" 
	echo "  For examples: $0 /dev/sdb desktop"
}

while true; do
	case $1 in
	"-h")
		usage
		exit
		;;
	*)
		break
		;;
	esac
done

check_args()
{
	if [[ ! $1 =~ ^/dev/sd[b-z]$ ]]; then
		echo "Parameter 1 does not meet the requirements."
		exit 1
	fi

	if [[ $2 != "desktop" && $2 != "no_desktop" && $2 != "busybox" ]]; then
		echo "Parameter 2 does not meet the requirements."
		exit 1
	fi
}
	
check_disk_device()
{
	
	correct_permission="brw-rw----"
	current_permission=$(stat -c %A $1)	
	
	max_attemps=3
	delay=1
	attemp=1

	if [ "$?" != "0" ]; then
		echo "error: no $1 found!"
		exit 1
	fi
		
	if [ "$current_permission" != "$correct_permission" ]; then
		echo "$1 node error, please reboot your computer"
		exit 1
	fi

	if mount | grep "$1" &> /dev/null; then
		while [ $attemp -le $max_attemps ]
		do	
			umount $11 > /dev/null 2>&1
			if [ $? -eq 0 ]; then
				break
			else
				if [ $attemp -lt $max_attemps ]; then
					echo "umount $11 failed. Retrying in $delay second..."
					sleep $delay
				else
					echo "Failed to umount $11, $(umount -v $11 2>&1)"
					exit 1
				fi
			fi
			attemp=$((attemp+1))
		done	
	fi
}

# The size of phytiumpi file system with or without a desktop may vary.
if [ "$2" == "desktop" ]; then
        count=15424
elif [ "$2" == "no_desktop" ]; then
        count=6208
else
	count=2112
fi

main()
{
	check_args $1 $2 
	check_disk_device $1
	echo "----------------------------$(date)-----------------------" >> dd.log
	dd if=./output/images/sdcard.img of=$1 bs=1M count=$count >> dd.log 2>&1	
	if [ "$?" != "0" ]; then
        	echo "dd to $1 failed"
        	exit 1
   	fi

	dd if=$1 of=tmp.img bs=1M count=$count >> dd.log 2>&1
	if [ "$?" != "0" ]; then
        	echo "dd to tmp.img failed"
        	exit 1
   	fi

	pre_md5value=$(md5sum ./output/images/sdcard.img | awk '{print $1}') && echo "sdcard_img_md5value is $pre_md5value" >> dd.log
	cur_md5value=$(md5sum tmp.img | awk '{print $1}') && echo "img_from_disk_md5value is $cur_md5value" >> dd.log
	
	echo "--------------------------------------------------------------------" >> dd.log
	
	if [ "$pre_md5value" = "$cur_md5value" ]; then
		echo "dd and md5_check success"
	else
		echo "md5_check failed"
	fi

	rm -f tmp.img
}

main $@

