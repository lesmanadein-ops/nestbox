# Nestbox's experimental Android 16 (API 36) guest ROM starter.
# Requires AOSP Android 16 source tree on a Linux build server (~300 GB disk).
PRODUCT_MAKEFILES := $(LOCAL_DIR)/nbox16_arm64.mk
COMMON_LUNCH_CHOICES := nbox16_arm64-userdebug
