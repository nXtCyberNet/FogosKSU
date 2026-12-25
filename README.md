# `fogos` KernelSU-Next + SUSFS (`5.4.302-moto`)

> NON-GKI Android kernel for **Motorola moto g45 5G (`fogos`, SM6375 / `holi`)** integrating **KernelSU-Next (`next-susfs`, `v1.1.1` / `12851`)**, **SUSFS `v1.5.5`**, and **17 ABI-safe `lineage-24.0` backports**.

---

## Target Snapshot

| Component | Details |
| :--- | :--- |
| **Source / Branch** | [`nXtCyberNet/android_kernel_motorola_sm6375`](https://github.com/nXtCyberNet/android_kernel_motorola_sm6375) (`fogos-ksun-susfs`) |
| **Upstream Base** | `LineageOS/android_kernel_motorola_sm6375` @ [`5504f9c8673a`](https://github.com/LineageOS/android_kernel_motorola_sm6375/commit/5504f9c8673a9a24f45bea28f126613c11d29201) |
| **Kernel** | Linux `5.4.302-moto` (NON-GKI, `CONFIG_LTO_CLANG=y`, `CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE=y`) |
| **Toolchain** | Android Clang `r563880c` (`21.0.0`) with full LLVM binutils (`LLVM=1 LLVM_IAS=1`, `ld.lld`) |
| **Root Stack** | [`pershoot/KernelSU-Next`](https://github.com/pershoot/KernelSU-Next) (`next-susfs`, `KSU_VERSION >= 12851`) |
| **Stealth Layer** | [`simonpunk/susfs4ksu`](https://gitlab.com/simonpunk/susfs4ksu) (`kernel-5.4`, `v1.5.5`) |
| **Tested ROM** | Evolution X `v12.0-20260729` (Android 17, boot image header `v3`) |

---

## Architecture & ABI Notes

- **Layered Defconfig Merge**: `build_fogos.sh` composes the final `.config` from four fragments in order:
  1. `vendor/holi-qgki_defconfig`
  2. `vendor/ext_config/lineage_moto-holi.config`
  3. `vendor/ext_config/moto-holi-fogos.config`
  4. `vendor/ext_config/fogos_ksun_susfs.config`
- **Out-of-Tree Hook Wiring**: `KernelSU-Next/` is cloned at build time and symlinked to `drivers/kernelsu -> ../KernelSU-Next/kernel`.
- **Vendor Module ABI Preservation**: Because this is a NON-GKI `5.4` kernel with 60 loadable vendor `.ko` modules, SUSFS stores its mount metadata inside `ANDROID_KABI_RESERVE(4)` in `struct vfsmount` — avoiding struct layout shifts and `vermagic` mismatches.
- **Hook Mode**: Uses Kprobes (`CONFIG_KSU_KPROBES_HOOK=y`) plus LSM security hooks (`CONFIG_KSU_LSM_SECURITY_HOOKS=y`) and threaded throne tracking (`CONFIG_KSU_THRONE_TRACKER_ALWAYS_THREADED=y`). `CONFIG_KSU_SUSFS_SUS_SU` is intentionally disabled.

---

## SUSFS `v1.5.5` Config & 5.4 Compatibility Patch

Enabled in [`fogos_ksun_susfs.config`](arch/arm64/configs/vendor/ext_config/fogos_ksun_susfs.config):

- `SUS_PATH`, `SUS_MOUNT`, `SUS_KSTAT`, `TRY_UMOUNT`, `OPEN_REDIRECT`
- `AUTO_ADD_SUS_KSU_DEFAULT_MOUNT`, `AUTO_ADD_SUS_BIND_MOUNT`, `AUTO_ADD_TRY_UMOUNT_FOR_BIND_MOUNT`
- `SPOOF_UNAME`, `SPOOF_CMDLINE_OR_BOOTCONFIG`, `HIDE_KSU_SUSFS_SYMBOLS`, `ENABLE_LOG`
- `SUS_MAP` (config set; command handler is compile-guarded for `v1.5.5` headers)

### Why [`0001-ksun-susfs-v1.5.5-5.4-compat.patch`](ksun_susfs_patches/0001-ksun-susfs-v1.5.5-5.4-compat.patch) exists

`next-susfs` targets newer SUSFS (`v1.5.9+`) and Linux `>= 5.9` APIs. The compat patch bridges four gaps cleanly:

| File | Fix |
| :--- | :--- |
| `kernel/Makefile` | Falls back from `origin/HEAD` to `HEAD` (or `2651`) when shallow-cloned, and clamps `KSU_VERSION >= 12851` so the manager matches `v1.1.1`. |
| `kernel/core_hook.c` | Guards `v1.5.9+` commands (`ADD_SUS_PATH_LOOP`, `SET_ANDROID_DATA_ROOT_PATH`, `SET_SDCARD_ROOT_PATH`, `HIDE_SUS_MNTS_FOR_ALL_PROCS`, `UMOUNT_FOR_ZYGOTE_ISO_SERVICE`, `ADD_SUS_MAP`, `ENABLE_AVC_LOG_SPOOFING`) with `#ifdef` and returns `-EOPNOTSUPP` for `CMD_SUSFS_SHOW_ENABLED_FEATURES`. |
| `kernel/core_hook.c` | Adds `ksu_try_umount()` forwarding wrapper for `susfs_try_umount_all()`. |
| `kernel/pkg_observer.c` | Adds a `fsnotify_ops.handle_event` shim for Linux `< 5.9` (replacing `handle_inode_event` which did not exist on `5.4`). |

---

## Kernel Subsystems & Backports

- **Filesystems**: EROFS (`xattr`, `posix_acl`, `security`, `zip`, `pcpu_kthread`, `hipri`), F2FS (`stat_fs`, `xattr`, `posix_acl`), OverlayFS (`redirect_always_follow`), TMPFS
- **Host Tooling Fix**: OpenSSL `4.x` compatibility in `scripts/extract-cert.c`
- **Unicode**: `CONFIG_UNICODE=y`
- **17 Cherry-Picked `lineage-24.0` Fixes** (zero `.ko` ABI break):
  - **Adreno / GPU**: `7475137f0091`, `ab499e8e5e7a`
  - **Display / Touch**: `feec2c26a8e3` (DSI HBM backlight race), `7cc2e78e40f3` (`touchscreen_mmi` gesture press check)
  - **QCOM / Storage**: `7069c8cb38f8` & `8b8ab2f46537` (`qseecom`), `f4ba593e91a9` & `11c689c2872e` (`icnss2`), `1ea49743a6c3` (`ufs-qcom`)
  - **Core / Net / Security**: `4b5b5b20952f` (`af_unix` UAF), `f4526aeed3fc` (`f2fs` compress UAF), `db44a74f9fae` (`tipc` double-free), `cb4928f986cc` (`crypto/drbg`), `d058b71b0394` (`crypto/ecc`), `8dce1820ddda` (`inet/frags`), `12714013a094` (`tun`), `089462b80f50` (`ipv4` RCU free)

---

## Build & Deployment Workflow

```bash
chmod +x build_fogos.sh
CLANG_DIR=/path/to/clang-r563880c ./build_fogos.sh
```

Resulting artifact: `../out/arch/arm64/boot/Image` (built with `OUT_DIR` overridable via env).

### Safe Test & Flash Flow

1. **Back up** your stock `boot_a.img` first.
2. **Unpack** the stock ROM `boot.img` with `unpack_bootimg` to preserve original ramdisk, cmdline, and offsets.
3. **Repack** with the compiled `Image` using `mkbootimg --header_version 3`.
4. **Live-boot test** before touching persistent storage:
   ```bash
   fastboot boot boot_ksu_susfs.img
   ```
5. Only after confirming clean boot and working hardware, flash to your active boot slot and install the **KernelSU-Next** manager (`v1.1.1` / `12851`).

> General KernelSU docs: [kernelsu.org/guide/installation.html](https://kernelsu.org/guide/installation.html)

---

## Verified on Hardware

`fastboot boot` validation on `fogos` (Evolution X `v12.0-20260729`):

- `sys.boot_completed=1`, `CONFIG_KSU_SUSFS=y`, `60` vendor `.ko` modules loaded
- `53/53` hardware sensors, Wi-Fi, JIO 4G LTE/IWLAN, audio, 3 cameras, FPC fingerprint, touch, charging
- Zero `BUG`, `Oops`, `vermagic`, or kprobe registration errors in `dmesg`

---

## Risks & Issue Reporting

Flashing custom kernels can cause bootloops or data loss — **back up your stock `boot_a.img` and proceed at your own risk.** Only use on ROMs matching the `fogos` SM6375 vendor module ABI.

When opening an issue on [GitHub Issues](https://github.com/nXtCyberNet/android_kernel_motorola_sm6375/issues), attach:
- ROM name/build date and `uname -a`
- Whether the failure occurs via `fastboot boot` or after flashing
- Relevant `dmesg` / `pstore` (`console-ramoops`) output

---

## Credits

- [LineageOS/android_kernel_motorola_sm6375](https://github.com/LineageOS/android_kernel_motorola_sm6375) — base SM6375 kernel tree
- [tiann/KernelSU](https://github.com/tiann/KernelSU) — original KernelSU
- [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) & [pershoot/KernelSU-Next](https://github.com/pershoot/KernelSU-Next) — `next-susfs` branch
- [simonpunk/susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu) — SUSFS `v1.5.5`
- [sidex15/susfs4ksu-module](https://github.com/sidex15/susfs4ksu-module) — userspace module

---

## Support Development

If this kernel helped you out, you can support the work here: [buymeacoffee.com/nxtcybernet](https://buymeacoffee.com/nxtcybernet)
