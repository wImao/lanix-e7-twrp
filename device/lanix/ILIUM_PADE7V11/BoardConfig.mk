#
# TWRP BoardConfig for Lanix Ilium Pad E7 (ILIUM_PADE7V11)
# Rockchip RK3126C, ARM 32-bit Cortex-A7, Android 8.1.0, NAND (rknand)
#
# All addresses, offsets and the command line were read from the header of the
# stock recovery.img (ANDROID! header, version 0).
#

DEVICE_PATH := device/lanix/ILIUM_PADE7V11

# Platform
TARGET_BOARD_PLATFORM := rk3126c
TARGET_BOOTLOADER_BOARD_NAME := rk30sdk
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# CPU (32-bit ARM, Cortex-A7)
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_SMP := true
ARCH_ARM_HAVE_NEON := true
ARCH_ARM_HAVE_TLS_REGISTER := true

# Kernel (stock Linux 4.4.103 zImage, LZO compressed)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_KERNEL_IMAGE_NAME := zImage

# Boot image header (verified against stock recovery.img)
#   kernel_addr  0x10008000 -> base 0x10000000 + 0x00008000
#   ramdisk_addr 0x11000000 -> base 0x10000000 + 0x01000000
#   second_addr  0x10f00000 -> base 0x10000000 + 0x00f00000
#   tags_addr    0x10000100 -> base 0x10000000 + 0x00000100
#   page size    2048
#   cmdline      "buildvariant=user"
#   os_version   8.1.0, patch level 2018-05
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_CMDLINE := buildvariant=user
BOARD_MKBOOTIMG_ARGS := --base 0x10000000 --pagesize 2048 --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 --second_offset 0x00f00000 --tags_offset 0x00000100

# Rockchip: the "second" area holds the RSCE resource image (rk-kernel.dtb + logos).
# Without --second, U-Boot has no device tree and the image will NOT boot.
# BOARD_MKBOOTIMG_ARGS is passed after the build system's own --cmdline/--os_version,
# and mkbootimg keeps the last value, so these also force the stock cmdline
# (otherwise an eng build would write "buildvariant=eng") and the stock versions.
BOARD_MKBOOTIMG_ARGS += --second $(DEVICE_PATH)/prebuilt/second.bin
BOARD_MKBOOTIMG_ARGS += --os_version 8.1.0 --os_patch_level 2018-05-05
BOARD_MKBOOTIMG_ARGS += --cmdline "buildvariant=user"

# Partitions (NAND, sizes from the mtdparts table in the kernel command line)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432        # boot      32 MiB
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 67108864    # recovery  64 MiB
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1241513984    # system  1184 MiB
BOARD_CACHEIMAGE_PARTITION_SIZE := 268435456      # cache    256 MiB
BOARD_USERDATAIMAGE_PARTITION_SIZE := 5808586752    # userdata 5539.5 MiB (0x78480000..0x1d2800000)
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SUPPRESS_SECURE_ERASE := true

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
BOARD_HAS_NO_SELECT_BUTTON := true
RECOVERY_SDCARD_ON_DATA := true
BOARD_RECOVERY_SWIPE := true

# Storage: internal storage lives on /data, microSD is mmcblk0, USB-OTG is sda
TW_INTERNAL_STORAGE_PATH := "/data/media/0"
TW_INTERNAL_STORAGE_MOUNT_POINT := "data"
TW_EXTERNAL_STORAGE_PATH := "/external_sd"
TW_EXTERNAL_STORAGE_MOUNT_POINT := "external_sd"
TW_DEFAULT_EXTERNAL_STORAGE := true

# Display: LVDS panel 1024x600 (landscape), density 160 (mdpi)
TW_THEME := landscape_mdpi
TARGET_SCREEN_WIDTH := 1024
TARGET_SCREEN_HEIGHT := 600
TW_BRIGHTNESS_PATH := "/sys/class/backlight/backlight/brightness"
TW_MAX_BRIGHTNESS := 128
TW_DEFAULT_BRIGHTNESS := 48
TW_NO_SCREEN_BLANK := true
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
RECOVERY_GRAPHICS_FORCE_USE_LINELENGTH := true

# Input: ignore the accelerometer nodes so they don't disturb the gslX680 touch
TW_INPUT_BLACKLIST := "sc7a20\x0agsensor"

# USB: the stock recovery uses configfs (controller 10180000.usb), set up by
# recovery/root/init.recovery.rk30board.rc, so drop TWRP's android_usb init.
TW_EXCLUDE_DEFAULT_USB_INIT := true
TARGET_USE_CUSTOM_LUN_FILE_PATH := /config/usb_gadget/g1/functions/mass_storage.0/lun.%d/file
# MTP enabled via libtwrpmtp-legacy (/dev/mtp_usb through configfs mtp.gs0)

# Features
TW_EXCLUDE_TWRPAPP := true
TW_INCLUDE_NTFS_3G := true
TW_INCLUDE_FUSE_EXFAT := true
TW_DEFAULT_LANGUAGE := es
TW_HAS_DOWNLOAD_MODE := true
TW_NO_LEGACY_PROPS := true
TW_USE_TOOLBOX := true
