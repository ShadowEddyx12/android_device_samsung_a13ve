#
# Custom bootimg.mk for Samsung MTK Devices (SM-A137F / a13ve)
# Appends SEANDROIDENFORCE magic bytes required by Samsung bootloader
# and automatically creates a flashable Odin recovery.tar
#

FLASH_IMAGE_TARGET ?= $(PRODUCT_OUT)/recovery.tar

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	@echo "Made boot image with Samsung magic: $@"

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(RECOVERYIMAGE_EXTRA_DEPS)
	@echo "----- Making recovery image ------"
	$(hide) if [ ! -f $(PRODUCT_OUT)/dtb.img ] && [ -f $(DEVICE_PATH)/prebuilt/dtb.img ]; then cp $(DEVICE_PATH)/prebuilt/dtb.img $(PRODUCT_OUT)/dtb.img; fi
	$(hide) $(MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) python3 external/avb/avbtool add_hash_footer --image $@ --partition_size $(BOARD_RECOVERYIMAGE_PARTITION_SIZE) --partition_name recovery --key external/avb/test/data/testkey_rsa4096.pem --algorithm SHA256_RSA4096 || true
	@echo "----- Appending SEANDROIDENFORCE to recovery image -----"
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	@echo "Made recovery image: $@"
	@echo "----- Creating Odin flashable tar: $(FLASH_IMAGE_TARGET) -----"
	$(hide) tar -cf $(FLASH_IMAGE_TARGET) -C $(PRODUCT_OUT) recovery.img
	@echo "============================================================"
	@echo "SUCCESS: Flashable Odin archive generated at:"
	@echo "$(FLASH_IMAGE_TARGET)"
	@echo "============================================================"
