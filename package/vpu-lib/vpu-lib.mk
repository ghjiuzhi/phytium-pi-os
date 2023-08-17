################################################################################
#
# vpu lib
#
################################################################################

VPU_LIB_VERSION = 9eff0ab36517f674ebb465bd0c9851b48d43f10a
VPU_LIB_SITE = ssh://git@gitlab.phytium.com.cn:12022/embedded/linux/vpu-lib.git
VPU_LIB_INSTALL_TARGET = YES
VPU_LIB_SITE_METHOD = git
VPU_LIB_DEPENDENCIES = linux

ifeq ($(BR2_PACKAGE_VPU_LIB_FIRMWARE),y)
define VPU_LIB_INSTALL_TARGET_CMDS
	cp -a $(@D)/$(BR2_PACKAGE_VPU_LIB_CPU_MODEL)/lib/firmware $(TARGET_DIR)/lib
endef
else
define VPU_LIB_INSTALL_TARGET_CMDS
        $(TARGET_MAKE_ENV) $(MAKE) -C $(@D) install DESTDIR=$(TARGET_DIR) CPU_MODEL=$(BR2_PACKAGE_VPU_LIB_CPU_MODEL)
endef
endif

$(eval $(generic-package))
