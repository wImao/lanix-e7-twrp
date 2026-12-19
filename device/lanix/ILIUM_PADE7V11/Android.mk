#
# TWRP device tree for Lanix Ilium Pad E7 (ILIUM_PADE7V11, Rockchip RK3126C)
#
LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),ILIUM_PADE7V11)
include $(call all-subdir-makefiles,$(LOCAL_PATH))
endif
