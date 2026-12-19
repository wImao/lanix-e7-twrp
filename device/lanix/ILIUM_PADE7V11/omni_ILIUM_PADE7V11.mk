#
# TWRP product makefile for Lanix Ilium Pad E7 (ILIUM_PADE7V11)
#

# Release name (used in the recovery image name)
PRODUCT_RELEASE_NAME := ILIUM_PADE7V11

# Inherit from the common Omni / TWRP configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/embedded.mk)
$(call inherit-product, vendor/omni/config/common.mk)

# Device identifier
PRODUCT_DEVICE := ILIUM_PADE7V11
PRODUCT_NAME := omni_ILIUM_PADE7V11
PRODUCT_BRAND := Lanix
PRODUCT_MODEL := LANIX_PAD_E7
PRODUCT_MANUFACTURER := Lanix

PRODUCT_BUILD_PROP_OVERRIDES += \
    BUILD_FINGERPRINT="Lanix/LANIX_ILIUM_PADE7/ILIUM_PADE7V11:8.1.0/ILIUMPADE7/SW_02:user/release-keys" \
    PRIVATE_BUILD_DESC="rk3126c-user 8.1.0 OPM5.171019.019 eng.sunzhi.20190222.101622 release-keys" \
    PRODUCT_NAME="LANIX_ILIUM_PADE7" \
    TARGET_DEVICE="ILIUM_PADE7V11"
