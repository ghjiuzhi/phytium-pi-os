################################################################################
#
# Weston and Qt Launcher
#
################################################################################

WESTON_QLAUNCHER_VERSION = 0.1
WESTON_QLAUNCHER_SITE = package/weston-qlauncher/src
WESTON_QLAUNCHER_SITE_METHOD = local
WESTON_QLAUNCHER_INSTALL_TARGET = YES

define  WESTON_QLAUNCHER_INSTALL_TARGET_CMDS
        mkdir -p $(TARGET_DIR)/etc/xdg/weston/
        mkdir -p $(TARGET_DIR)/etc/profile.d/
        mkdir -p $(TARGET_DIR)/lib/systemd/system/
        $(INSTALL) -m 644 -D $(@D)/weston.ini $(TARGET_DIR)/etc/xdg/weston/
        $(INSTALL) -m 755 -D $(@D)/weston.sh  $(TARGET_DIR)/etc/profile.d/
        $(INSTALL) -m 755 -D $(@D)/qtwayland.sh $(TARGET_DIR)/etc/profile.d/
        $(INSTALL) -m 644 -D $(@D)/launcher.service $(TARGET_DIR)/lib/systemd/system/
        $(INSTALL) -m 644 -D $(@D)/.bash_profile $(TARGET_DIR)/root
	touch $(TARGET_DIR)/root/.weston
endef

define ENABLE_WESTON_QLAUNCHER_SERVICE
	mkdir -p $(TARGET_DIR)/etc/systemd/system/graphical.target.wants/
	ln -sf /lib/systemd/system/launcher.service $(TARGET_DIR)/etc/systemd/system/graphical.target.wants/launcher.service
endef

WESTON_QLAUNCHER_POST_INSTALL_TARGET_HOOKS += ENABLE_WESTON_QLAUNCHER_SERVICE

$(eval $(generic-package))
