#!/usr/bin/env bash

main()
{
	# $1 - the current rootfs directory, skeleton-custom or target
	if grep -Eq "^BR2_PACKAGE_PHYTIUM_OPTEE=y$" ${BR2_CONFIG}; then
		# add tee-supplicant systemd service
		cp -dpf package/phytium-optee/phytium-tee-supplicant.service $1/lib/systemd/system/phytium-tee-supplicant.service
		# default set start tee-supplicant
		ln -sf /lib/systemd/system/phytium-tee-supplicant.service $1/etc/systemd/system/sysinit.target.wants/phytium-tee-supplicant.service
	fi

	# alsa UCM
	if grep -Eq "^BR2_PACKAGE_PHYTIUM_DESKTOP_TOOLS=y$" ${BR2_CONFIG}; then
		ln -sf ../../Phytium/es8336/es8336.conf $1/usr/share/alsa/ucm2/conf.d/simple-card/phytium,pe220x-i2s-audio.conf
		ln -sf ../../Phytium/PMDK-I2S/PMDK-I2S.conf $1/usr/share/alsa/ucm2/conf.d/PMDK-I2S/PMDK-I2S.conf
	fi

	# zram
        if grep -Eq "^BR2_PACKAGE_PHYTIUM_ZRAM=y$" ${BR2_CONFIG}; then
        	sudo chroot ${1} systemctl enable phytium-zram-config.service
	fi
	# pwm-fan.service
	sudo chroot ${1} systemctl enable pwm-fan.service
	exit $?
}

main $@
