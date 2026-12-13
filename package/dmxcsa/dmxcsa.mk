################################################################################
#
# dmxcsa - in-kernel CSA-ALT descrambler
#
# Prebuilt module from the NI-compatible 2.0.0 release. The release contains
# modules built against the exact Neutrino-Images kernels.
#
################################################################################

DMXCSA_VERSION = 2.0.0
DMXCSA_DIR =
DMXCSA_SOURCE = dmxcsa-ni_$(BOXMODEL)-$(KERNEL_VERSION).ko
DMXCSA_SITE = https://github.com/oe-alliance-kernels/dmxcsa-modules/releases/download/$(DMXCSA_VERSION)

# The module is built against the NI kernel; install it without modification.
define DMXCSA_INSTALL_MODULE
	$(INSTALL_DATA) -D $(DL_DIR)/$(DMXCSA_SOURCE) $(TARGET_modulesdir)/extra/dmxcsa.ko
endef
DMXCSA_INDIVIDUAL_HOOKS += DMXCSA_INSTALL_MODULE

# Load after the DVB demux node is available.
define DMXCSA_INSTALL_INIT_SCRIPT
	$(INSTALL_EXEC) -D $(PKG_FILES_DIR)/dmxcsa.init $(TARGET_sysconfdir)/init.d/dmxcsa
	$(UPDATE-RC.D) dmxcsa start 66 S .
endef
DMXCSA_INDIVIDUAL_HOOKS += DMXCSA_INSTALL_INIT_SCRIPT

define DMXCSA_LINUX_RUN_DEPMOD
	$(LINUX_RUN_DEPMOD)
endef
DMXCSA_TARGET_FINALIZE_HOOKS += DMXCSA_LINUX_RUN_DEPMOD

dmxcsa: | $(TARGET_DIR)
	$(call individual-package,$(PKG_NO_EXTRACT) $(PKG_NO_PATCHES))
