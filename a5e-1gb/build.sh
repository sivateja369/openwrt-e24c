#!/usr/bin/env bash
# Build OpenWrt for the Radxa Cubie A5E (1GB) on Ubuntu 22.04/24.04 (or WSL2 Ubuntu).
# Usage: ./build.sh            -> image in openwrt/bin/targets/rockchip/armv8/
set -euo pipefail

OPENWRT_COMMIT=15df7fcd242532da47172358bcab226228919ca2   # tested base (main, 2026-11-26)
HERE="$(cd "$(dirname "$0")" && pwd)"

if [ "$(id -u)" = 0 ]; then echo "Do not run as root."; exit 1; fi

sudo apt-get update
sudo apt-get install -y build-essential clang flex bison g++ gawk gcc-multilib \
  g++-multilib gettext git libncurses-dev libssl-dev python3-setuptools \
  python3-dev python3-pyelftools libgnutls28-dev rsync swig unzip zlib1g-dev \
  file wget device-tree-compiler

if [ ! -d openwrt ]; then
  git clone https://github.com/openwrt/openwrt.git
fi
cd openwrt
git fetch origin "$OPENWRT_COMMIT" 2>/dev/null || git fetch origin
git checkout -f "$OPENWRT_COMMIT"
git clean -fdq -e dl -e feeds -e staging_dir -e build_dir

git -c user.name=build -c user.email=build@localhost am "$HERE"/0001-uboot-sunxi-cubie-a5e-1gb-dram.patch

./scripts/feeds update -a
./scripts/feeds install -a

cp "$HERE"/a5e.config .config
make defconfig

make download -j8
make -j"$(nproc)" || make -j1 V=s

echo
echo "Done. Images:"
ls -1 bin/targets/sunxi/cortexa53/*cubie-a5e*
