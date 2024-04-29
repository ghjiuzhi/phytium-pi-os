################################################################################
#
# kernel-headers
#
################################################################################

# This package is used to provide Linux kernel headers for
# building out-of-tree kernel modules.
KERNEL_HEADERS_DEPENDENCIES = linux

define KERNEL_HEADERS_CONFIGURE_CMDS
	cp $(KERNEL_HEADERS_PKGDIR)/kernel_headers_install.sh $(@D)
endef

define KERNEL_HEADERS_INSTALL_TARGET_CMDS
	$(@D)/kernel_headers_install.sh $(TARGET_DIR) $(LINUX_VERSION_PROBED) $(LINUX_DIR)
endef

$(eval $(generic-package))
