################################################################################
#
# phytium-ota
#
################################################################################

PHYTIUM_OTA_VERSION = 0.1
PHYTIUM_OTA_SITE = package/phytium-ota/src
PHYTIUM_OTA_SITE_METHOD = local
PHYTIUM_OTA_INSTALL_TARGET = YES

define  PHYTIUM_OTA_INSTALL_TARGET_CMDS
        mkdir -p $(TARGET_DIR)/usr/bin
	mkdir -p $(TARGET_DIR)/usr/lib/phytium/
	$(INSTALL) -m 755 -D $(@D)/phytium_ota $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 755 -D $(@D)/check-hash $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 755 -D $(@D)/check-latest $(TARGET_DIR)/usr/bin/
	$(INSTALL) -m 755 -D $(@D)/rootfs_ota $(TARGET_DIR)/usr/bin/
        cp -rf $(@D)/phytium-ota-hash/ $(TARGET_DIR)/usr/lib/phytium/
        cp -rf $(@D)/phytium-ota-latest/ $(TARGET_DIR)/usr/lib/phytium/
endef

$(eval $(generic-package))
