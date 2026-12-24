#!/usr/bin/env bash
set -euo pipefail

# Build script for Motorola moto g45 5G (fogos / SM6375)
# Kernel: 5.4.302-moto (base 5504f9c8673a9a24f45bea28f126613c11d29201)
# Features: KernelSU Next (next-susfs v1.1.1) + SUSFS v1.5.5 (NON-GKI) + 17 fixes

CLANG_DIR="${CLANG_DIR:-$(pwd)/../clang}"
OUT_DIR="${OUT_DIR:-$(pwd)/../out}"

if [ ! -d "KernelSU-Next" ]; then
  git clone --depth=1 -b next-susfs https://github.com/pershoot/KernelSU-Next.git KernelSU-Next
  git -C KernelSU-Next apply "$(pwd)/ksun_susfs_patches/0001-ksun-susfs-v1.5.5-5.4-compat.patch"
fi

if [ ! -L "drivers/kernelsu" ]; then
  ln -sf ../KernelSU-Next/kernel drivers/kernelsu
fi

export PATH="$CLANG_DIR/bin:$PATH"

make O="$OUT_DIR" ARCH=arm64 SUBARCH=arm64 LLVM=1 LLVM_IAS=1 CC=clang LD=ld.lld \
  vendor/holi-qgki_defconfig \
  vendor/ext_config/lineage_moto-holi.config \
  vendor/ext_config/moto-holi-fogos.config \
  vendor/ext_config/fogos_ksun_susfs.config

make O="$OUT_DIR" ARCH=arm64 SUBARCH=arm64 LLVM=1 LLVM_IAS=1 \
  CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy \
  OBJDUMP=llvm-objdump STRIP=llvm-strip -j"$(nproc)" Image

echo "Built: $OUT_DIR/arch/arm64/boot/Image"
