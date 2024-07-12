################################################################################
#
# phytium-tools
#
################################################################################

PHYTIUM_TOOLS_VERSION = 0.1
PHYTIUM_TOOLS_SITE = package/phytium-tools/src
PHYTIUM_TOOLS_SITE_METHOD = local
PHYTIUM_TOOLS_INSTALL_TARGET_CMDS = YES

define  PHYTIUM_TOOLS_INSTALL_TARGET_CMDS
        mkdir -p $(TARGET_DIR)/usr/bin
	mkdir -p $(TARGET_DIR)/lib/firmware/rtlbt
	mkdir -p $(TARGET_DIR)/lib/systemd/system/
	mkdir -p $(TARGET_DIR)/usr/share/images/desktop-base/
	mkdir -p $(TARGET_DIR)/usr/share/lightdm/lightdm-gtk-greeter.conf.d/
	mkdir -p $(TARGET_DIR)/usr/share/desktop-base/profiles/xdg-config/xfce4/xfconf/xfce-perchannel-xml/
	mkdir -p $(TARGET_DIR)/lib/firmware/rtw88/
	mkdir -p $(TARGET_DIR)/lib/firmware/rtl_bt/
	mkdir -p $(TARGET_DIR)/etc/modprobe.d/
	mkdir -p $(TARGET_DIR)/var/lib/alsa/
	mkdir -p $(TARGET_DIR)/usr/share/alsa/ucm2/
	mkdir -p $(TARGET_DIR)/usr/share/alsa/ucm2/conf.d/simple-card/
	mkdir -p $(TARGET_DIR)/usr/share/alsa/ucm2/conf.d/PMDK-I2S/
	mkdir -p $(TARGET_DIR)/home/user/.config/autostart/
	$(INSTALL) -m 777 -D $(@D)/dark.jpg $(TARGET_DIR)/usr/share/images/desktop-base/
	$(INSTALL) -m 755 -D $(@D)/01_debian.conf $(TARGET_DIR)/usr/share/lightdm/lightdm-gtk-greeter.conf.d/
	$(INSTALL) -m 755 -D $(@D)/xfce4-desktop.xml  $(TARGET_DIR)/usr/share/desktop-base/profiles/xdg-config/xfce4/xfconf/xfce-perchannel-xml/
	$(INSTALL) -m 755 -D $(@D)/rtlbt/* $(TARGET_DIR)/lib/firmware/rtlbt/
	$(INSTALL) -m 755 -D $(@D)/rtk_hciattach $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 755 -D $(@D)/resize.sh  $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 644 -D $(@D)/systemd-hciattach.service $(TARGET_DIR)/lib/systemd/system/
	$(INSTALL) -m 755 -D $(@D)/runtime_replace_bootloader.sh $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 444 -D $(@D)/rtw8821c_fw.bin $(TARGET_DIR)/lib/firmware/rtw88/
	$(INSTALL) -m 755 -D $(@D)/rc.local $(TARGET_DIR)/etc/
	$(INSTALL) -m 755 -D $(@D)/rtlbt/rtl8821c_config $(TARGET_DIR)/lib/firmware/rtl_bt/rtl8821c_config.bin
	$(INSTALL) -m 755 -D $(@D)/rtlbt/rtl8821c_fw $(TARGET_DIR)/lib/firmware/rtl_bt/rtl8821c_fw.bin
	$(INSTALL) -m 755 -D $(@D)/rtw88.conf $(TARGET_DIR)/etc/modprobe.d/
	$(INSTALL) -m 644 -D $(@D)/asound.state $(TARGET_DIR)/var/lib/alsa/
	cp -rf $(@D)/Phytium/ $(TARGET_DIR)/usr/share/alsa/ucm2/
	$(INSTALL) -m 755 -D $(@D)/switch_to_headphone.sh  $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 644 -D $(@D)/sound_output_device_switching.desktop  $(TARGET_DIR)/home/user/.config/autostart/
endef

$(eval $(generic-package))
