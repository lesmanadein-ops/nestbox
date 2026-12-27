# Nestbox Android 16 (API 36) virtual phone starter board config.
# Adapted from nbox13_arm64. Keep flattened APEX (sandbox has no loop devices).

include build/make/target/board/emulator_arm64/BoardConfig.mk

TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_MAX_PAGE_SIZE_SUPPORTED := 16384
