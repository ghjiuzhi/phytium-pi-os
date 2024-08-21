################################################################################
#
# phytium-firstlogin
#
################################################################################

PHYTIUM_FIRSTLOGIN_VERSION = 0.1
PHYTIUM_FIRSTLOGIN_SITE = package/phytium-firstlogin/src
PHYTIUM_FIRSTLOGIN_SITE_METHOD = local
PHYTIUM_FIRSTLOGIN_INSTALL_TARGET_CMDS = YES

define  PHYTIUM_FIRSTLOGIN_INSTALL_TARGET_CMDS
        mkdir -p $(TARGET_DIR)/etc/systemd/system/serial-getty@.service.d/
        mkdir -p $(TARGET_DIR)/etc/systemd/system/getty@.service.d/
	mkdir -p $(TARGET_DIR)/usr/lib/phytium/
	$(INSTALL) -m 664 -D $(@D)/override.conf $(TARGET_DIR)/etc/systemd/system/serial-getty@.service.d/
	$(INSTALL) -m 664 -D $(@D)/override.conf $(TARGET_DIR)/etc/systemd/system/getty@.service.d/
	$(INSTALL) -m 644 -D $(@D)/phytium-check-first-login.sh $(TARGET_DIR)/etc/profile.d/
	touch $(TARGET_DIR)/root/.not_logged_in_yet
	$(INSTALL) -m 755 -D $(@D)/phytium-firstlogin $(TARGET_DIR)/usr/lib/phytium/
	$(INSTALL) -m 644 -D $(@D)/phytium-disable-autologin.timer $(TARGET_DIR)/lib/systemd/system/
	$(INSTALL) -m 644 -D $(@D)/phytium-disable-autologin.service $(TARGET_DIR)/lib/systemd/system/
endef

$(eval $(generic-package))
