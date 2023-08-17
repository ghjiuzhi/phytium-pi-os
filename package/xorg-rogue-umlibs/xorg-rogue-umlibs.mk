################################################################################
#
# XORG-firmware
#
################################################################################

XORG_ROGUE_UMLIBS_VERSION = d2aaea793faf8806e771e9f0278487208396146b
XORG_ROGUE_UMLIBS_CUSTOM_REPO_URL = ssh://git@gitlab.phytium.com.cn:12022/embedded/linux/phytium-rogue-umlibs.git
XORG_ROGUE_UMLIBS_SITE = $(call qstrip,$(XORG_ROGUE_UMLIBS_CUSTOM_REPO_URL))
XORG_ROGUE_UMLIBS_SITE_METHOD = git

define XORG_ROGUE_UMLIBS_BUILD_CMDS
        $(TARGET_MAKE_ENV) $(MAKE) -C $(@D) all
endef

ifeq ($(BR2_PACKAGE_XORG_ROGUE_UMLIBS_FIRMWARE),y)
define XORG_ROGUE_UMLIBS_INSTALL_TARGET_CMDS
	cp -a $(@D)/targetfs/phytium-linux/xorg/lib/firmware $(TARGET_DIR)/lib
endef
else
define XORG_ROGUE_UMLIBS_INSTALL_TARGET_CMDS
        $(TARGET_MAKE_ENV) $(MAKE) -C $(@D) install DESTDIR=$(TARGET_DIR) WINDOW_SYSTEM=xorg
endef
endif

$(eval $(generic-package))
