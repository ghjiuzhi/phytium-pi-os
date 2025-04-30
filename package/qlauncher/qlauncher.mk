################################################################################
#
# Qt Launcher
#
################################################################################

QLAUNCHER_VERSION = abd9b187804c60be2b34dee1917e36e5c7ab917d
QLAUNCHER_SITE = https://gitee.com/murphy-wong/qtlauncher.git
QLAUNCHER_SITE_METHOD = git

#QLAUNCHER_DEPENDENCIES = qt5base pcre2
QLAUNCGER_INSTALL_TARGET = YES

define QLAUNCHER_INSTALL_TARGET_CMDS
        $(INSTALL) -D -m 755 $(@D)/launcher $(TARGET_DIR)/usr/bin/QLauncher
endef

$(eval $(qmake-package))
