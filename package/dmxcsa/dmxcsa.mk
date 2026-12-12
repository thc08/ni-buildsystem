################################################################################
#
# dmxcsa
#
################################################################################

# The in-kernel CSA-ALT descrambler, prebuilt per box and kernel; there are no
# sources. Taken from oe-alliance-core meta-oe/recipes-kernel/dmxcsa.
DMXCSA_VERSION = 2.0-preview5
DMXCSA_DIR =
DMXCSA_SOURCE = dmxcsa-$(DMXCSA_MACHINE_$(BOXMODEL))-$(KERNEL_VERSION).ko
DMXCSA_SITE = https://github.com/oe-alliance-kernels/dmxcsa-modules/releases/download/$(DMXCSA_VERSION)

# NI-specific prebuilt modules are published for these two target boxes.
# Both NI kernels are 4.10.12; no dmxcsa source is built or compiled here.
DMXCSA_MACHINE_hd51 = ni_hd51
DMXCSA_MACHINE_e4hdultra = ni_e4hdultra

# Install the prebuilt NI module unchanged. In particular, do not strip
# __versions or bypass the kernel's symbol-version checks.
define DMXCSA_INSTALL_MODULE
	$(INSTALL) -d $(TARGET_modulesdir)/extra
	cp $(DL_DIR)/$(DMXCSA_SOURCE) $(TARGET_modulesdir)/extra/dmxcsa.ko
	chmod 0644 $(TARGET_modulesdir)/extra/dmxcsa.ko
endef
DMXCSA_INDIVIDUAL_HOOKS += DMXCSA_INSTALL_MODULE

# started in runlevel S like in oe-alliance, before the camd and neutrino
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
