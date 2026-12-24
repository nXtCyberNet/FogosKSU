# Motorola moto g45 5G (`fogos`) — KernelSU Next + SUSFS v1.5.5

Custom 5.4.302 kernel branch based on `LineageOS/android_kernel_motorola_sm6375` commit [`5504f9c8673a`](https://github.com/LineageOS/android_kernel_motorola_sm6375/commit/5504f9c8673a9a24f45bea28f126613c11d29201) (matching Evolution X `v12.0-20260729` / Android 17).

## Included Features
- **KernelSU Next** (`pershoot/KernelSU-Next`, `next-susfs` `v1.1.1`, Kprobes hook mode)
- **SUSFS `v1.5.5` (NON-GKI)** (`simonpunk/susfs4ksu`, `kernel-5.4` branch):
  - `sus_path`, `sus_mount`, `sus_kstat`, `try_umount`, `spoof_uname`, `spoof_cmdline_or_bootconfig`, `open_redirect`, `hide_ksu_susfs_symbols`, `enable_log`
  - Uses `ANDROID_KABI_RESERVE(4)` in `struct vfsmount` (zero struct ABI change)
- **Host OpenSSL 4.x compatibility fix** in `scripts/extract-cert.c`
- **17 backported bug/security fixes** from newer `lineage-24.0` commits (zero vendor `.ko` ABI break):
  - Adreno/GPU: `7475137f0091`, `ab499e8e5e7a`
  - Display/Touch: `feec2c26a8e3` (DSI HBM backlight race), `7cc2e78e40f3` (`touchscreen_mmi` gesture press check)
  - QCOM/UFS: `7069c8cb38f8`, `8b8ab2f46537` (`qseecom`), `f4ba593e91a9`, `11c689c2872e` (`icnss2`), `1ea49743a6c3` (`ufs-qcom`)
  - Core/Security: `4b5b5b20952f` (`af_unix` UAF), `f4526aeed3fc` (`f2fs` compress UAF), `db44a74f9fae` (`tipc` double-free), `cb4928f986cc` (`crypto/drbg`), `d058b71b0394` (`crypto/ecc`), `8dce1820ddda` (`inet/frags`), `12714013a094` (`tun`), `089462b80f50` (`ipv4` RCU free)

## Compatibility Patches
- `ksun_susfs_patches/0001-ksun-susfs-v1.5.5-5.4-compat.patch`:
  - `pkg_observer.c`: `fsnotify_ops.handle_event` wrapper for Linux `< 5.9`
  - `core_hook.c`: `ksu_try_umount` alias + `#ifdef` guards for SUSFS v1.5.9+ commands absent in v1.5.5

## Tested On
- Device: Motorola moto g45 5G (`fogos`, SM6375 / `holi`)
- ROM: Evolution X `v12.0-20260729` (Android 17, header v3)
- Compiler: Android clang `r563880c` (21.0.0)
- Verified via `fastboot boot`: `sys.boot_completed=1`, `53/53` h/w sensors, Wi-Fi, JIO 4G LTE/IWLAN, audio, 3 cameras, FPC fingerprint, touch, charging, 60 vendor `.ko` modules loaded, `CONFIG_KSU_SUSFS=y`, zero `BUG`/`Oops`/`vermagic`/kprobe errors.

## Build
```bash
chmod +x build_fogos.sh
CLANG_DIR=/path/to/clang-r563880c ./build_fogos.sh
```
Output: `../out/arch/arm64/boot/Image` (repack with your ROM's stock `boot.img` using `unpack_bootimg` + `mkbootimg --header_version 3` and test with `fastboot boot` before flashing).

> **Warning:** Always back up your stock `boot_a.img` before flashing. Flashing custom kernels carries brick/bootloop risk.

## Credits
- [LineageOS/android_kernel_motorola_sm6375](https://github.com/LineageOS/android_kernel_motorola_sm6375)
- [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) / [pershoot/KernelSU-Next](https://github.com/pershoot/KernelSU-Next)
- [simonpunk/susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu)
