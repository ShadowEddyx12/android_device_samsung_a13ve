# TWRP Device Tree for Samsung Galaxy A13 4G MTK (SM-A137F / `a13ve`)

Unofficial TeamWin Recovery Project (TWRP) `3.7.1_12` device tree for the **Samsung Galaxy A13 4G MediaTek (SM-A137F / `a13ve`)**.

> **Warning**
> - This tree and its builds are **only** for the MediaTek Helio G80 (`MT6769`) variant: **`SM-A137F` / `a13ve`**. Do **not** flash builds on the Exynos variant (`SM-A135F`) or 5G variant (`SM-A136x`).
> - Unlocking the bootloader permanently trips **Samsung Knox (`0x1`)**.
> - Pre-built `vbmeta.img` / `vbmeta_system.img` packaged in the Odin release TAR are strictly for **Android 14 / Binary 12 (`A137FXXSCEZB1`, EUX)** with the original `SignerVer02` trailer preserved.

## Device Specifications

| Component | Details |
| :--- | :--- |
| **Model** | Samsung Galaxy A13 4G (`SM-A137F`) |
| **Codename** | `a13ve` |
| **SoC / Platform** | MediaTek Helio G80 (`mt6768` / `mt6769t`) |
| **GPU** | Mali-G52 |
| **CPU Arch** | `arm64-v8a` (Cortex-A55) / `armeabi-v7a` (Cortex-A53) |
| **Kernel** | Linux 4.19 (prebuilt `Image.gz` + `dtb.img` + `dtbo.img`) |
| **Display** | 1080 x 2400 (`RGBA_8888`, fbdev) |
| **Boot Header** | Version 2 (`pagesize 2048`) |
| **Recovery Size** | 32 MiB (`33554432` bytes) + `SEANDROIDENFORCE` |
| **Dynamic Partitions** | Super (`6417285120` bytes: `system`, `vendor`, `product`, `odm`) |
| **Userdata FS** | `f2fs` (FBE v2) |
| **Tested Stock Base** | Android 14 / Binary 12 (`A137FXXSCEZB1`, EUX) |

## Status

### Working
- Booting into TWRP via Odin (`AP` slot) on `A137FXXSCEZB1` (Android 14 / Binary 12)
- Display and touchscreen (`fix_touch.sh` / `tsp_touch_fix.sh`)
- Internal storage and dynamic/logical partitions (`system`, `vendor`, `product`, `odm`, `data`, `metadata`, `cache`)
- MicroSD card detection and mounting (confirmed working on **FAT32**; `/system/bin/exfat-fuse` wrapper redirecting to kernel `sdfat` driver is included for exFAT, untested)
- Samsung-specific partition entries for backup/restore (`efs`, `sec_efs`, `nvram`, `nvdata`, `nvcfg`, `prism`, `optics`, `up_param`, `super`)
- Flashing ZIPs and images from MicroSD card

### Known Issues
- **USB communication with PC (MTP, ADB, ADB Sideload)** is currently **not working** in recovery. Transfer files to the MicroSD card from Android OS or a card reader and flash from TWRP.
- Cancelling **ADB Sideload** freezes the UI on the cancelling screen (force reboot with `Vol Down + Power`).
- Slight input lag on the TWRP on-screen keyboard.
- The `exfat-fuse` -> `sdfat` wrapper has not yet been tested on an exFAT-formatted MicroSD card.

## Key Patches Included in `recovery/root/`
- `init.recovery.usb.rc`: ConfigFS setup derived from stock `/vendor/etc/init/hw/init.mt6768.usb.rc` (`musb_hdrc` `kernel_init_done 1`, `sys.usb.configfs=1`, `musb-hdrc`, Samsung VID `0x04E8`, MTP `os_desc`, `ffs.mtp` ready check). Contributions/logs to fix USB HAL bring-up in recovery are welcome.
- `init.recovery.mt6768.rc` & `init.recovery.mt6769t.rc`: Touch panel fix service and removable storage mount points.
- `system/bin/exfat-fuse`: Wrapper routing TWRP exFAT mount calls to the kernel `sdfat` driver.
- `system/etc/recovery.fstab` & `system/etc/twrp.flags`: Removed duplicate `/external_sd` entry, removed `fsflags="utf8"`, and cleaned `first_stage_mount` flags from logical partition entries.

## Build Instructions

```bash
# Initialize TWRP 12.1 minimal manifest
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c -j$(nproc --all) --no-tags --no-clone-bundle

# Clone this device tree
git clone -b twrp-12.1 https://github.com/ShadowEddyx12/android_device_samsung_a13ve.git device/samsung/a13ve

# Build recovery image
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_a13ve-eng
mka recoveryimage
```

For Odin flashing, sign/add the AVB 2.0 hash footer (`SHA256_RSA4096`), append `SEANDROIDENFORCE`, and package `recovery.img` together with matching disabled `vbmeta.img` / `vbmeta_system.img` in a `ustar` `.tar` archive.

## Credits
- [TeamWin Recovery Project (TWRP)](https://twrp.me/)
- Samsung & MediaTek open-source / community developers
- Maintained by **ShadowEddyx12**

## License
Apache License 2.0 (see file headers).
