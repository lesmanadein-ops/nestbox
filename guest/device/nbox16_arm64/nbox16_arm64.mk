# Nestbox Android 16 (API 36) virtual phone product definition (starter).
# Requires matching guest patches, VINTF matrix, and BPF/netd shims
# documented in docs/AUDIT-RUST-ANDROID16.md.

QEMU_USE_SYSTEM_EXT_PARTITIONS := true
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_ENFORCE_ARTIFACT_PATH_REQUIREMENTS := relaxed

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_system.mk)

$(call inherit-product, $(SRC_TARGET_DIR)/product/handheld_system_ext.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/telephony_system_ext.mk)

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_product.mk)

$(call inherit-product-if-exists, device/generic/goldfish/arm64-vendor.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulator_vendor.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/board/emulator_arm64/device.mk)

LOCAL_PATH := device/nestbox/nbox16_arm64

PRODUCT_NAME := nbox16_arm64
PRODUCT_DEVICE := nbox16_arm64
PRODUCT_BRAND := Nestbox
PRODUCT_MANUFACTURER := Nestbox
PRODUCT_MODEL := Nestbox Android 16 virtual phone
PRODUCT_BROKEN_VERIFY_USES_LIBRARIES := true
