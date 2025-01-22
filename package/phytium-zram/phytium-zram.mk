################################################################################
#
# phytium-zram
#
################################################################################

PHYTIUM_ZRAM_VERSION = 0.1
PHYTIUM_ZRAM_SITE = package/phytium-zram/src
PHYTIUM_ZRAM_SITE_METHOD = local
PHYTIUM_ZRAM_INSTALL_TARGET = YES

define  PHYTIUM_ZRAM_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/lib/phytium/
	mkdir -p $(TARGET_DIR)/etc/modules-load.d/
	$(INSTALL) -m 664 -D $(@D)/phytium-zram-user-config $(TARGET_DIR)/etc/default/
	$(INSTALL) -m 755 -D $(@D)/phytium-zram-config $(TARGET_DIR)/usr/lib/phytium/
	$(INSTALL) -m 644 -D $(@D)/phytium-zram-config.service $(TARGET_DIR)/lib/systemd/system/
	$(INSTALL) -m 644 -D $(@D)/zram.conf $(TARGET_DIR)/etc/modules-load.d/
endef

$(eval $(generic-package))
