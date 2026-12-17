################################################################################
#
# ap6611s-firmware
#
################################################################################

AP6611S_FIRMWARE_VERSION = 316863bcae02ba6829e65f479e35cac8ebf4d657
AP6611S_FIRMWARE_SITE = $(call github,armbian,firmware,$(AP6611S_FIRMWARE_VERSION))
AP6611S_FIRMWARE_LICENSE = PROPRIETARY
AP6611S_FIRMWARE_LICENSE_FILES = README.md

define AP6611S_FIRMWARE_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/lib/firmware/ap6275p $(TARGET_DIR)/lib/firmware/brcm
	$(INSTALL) -D -m 0644 $(@D)/ap6275p/fw_syn43711a0_sdio.bin \
		$(TARGET_DIR)/lib/firmware/ap6275p/fw_syn43711a0_sdio.bin
	$(INSTALL) -D -m 0644 $(@D)/ap6275p/nvram_ap6611s.txt \
		$(TARGET_DIR)/lib/firmware/ap6275p/nvram_ap6611s.txt
	$(INSTALL) -D -m 0644 $(@D)/ap6275p/clm_syn43711a0.blob \
		$(TARGET_DIR)/lib/firmware/ap6275p/clm_syn43711a0.blob
	$(INSTALL) -D -m 0644 $(@D)/ap6275p/config.txt \
		$(TARGET_DIR)/lib/firmware/ap6275p/config_syn43711a0.txt
	$(INSTALL) -D -m 0644 $(@D)/brcm/SYN43711A0.hcd \
		$(TARGET_DIR)/lib/firmware/brcm/SYN43711A0.hcd
	$(INSTALL) -D -m 0644 $(@D)/brcm/SYN43711A0.hcd \
		$(TARGET_DIR)/lib/firmware/SYN43711A0.hcd
endef

$(eval $(generic-package))
