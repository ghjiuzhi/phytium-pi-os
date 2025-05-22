################################################################################
#
# rtl8821cs
#
################################################################################
RTL8821CS_VERSION = b146d555586a0fdd4a1c30b24a10c98d4d620100
RTL8821CS_SITE = https://gitee.com/phytium_embedded/phytium-rogue-umlibs.git
RTL8821CS_SITE_METHOD = git

RTL8821CS_MODULE_MAKE_OPTS = \
        CONFIG_RTL8821CS=m \
	INSTALL_MOD_DIR="rtl8821cs" \

RTL8821CS_MODULE_SUBDIRS =  rtl8821cs/rtl8821cs/

RTL8821CS_POST_EXTRACT_HOOKS += RTL8821CS_DECOMPRESSION_CMDS
define RTL8821CS_DECOMPRESSION_CMDS
	$(TAR) xf $(@D)/rtl8821cs/rtl8821cs.tar.gz -C $(@D)/rtl8821cs
endef

$(eval $(kernel-module))
$(eval $(generic-package))
