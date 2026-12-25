#!/bin/bash
set -e

# Remove old packages
rm -rf feeds/luci/applications/luci-app-dae feeds/packages/net/dae

# Clone new packages
git clone https://github.com/daeuniverse/openwrt-packages --single-branch --depth=1 clone/daepkg
DAE_TAG="v$(sed -n 's/^PKG_VERSION:=//p' clone/daepkg/dae/Makefile | sed 's/.*,//; s/)$//')"
git clone --recurse-submodules --depth=1 --branch "$DAE_TAG" https://github.com/daeuniverse/dae clone/daepkg/dae/src

# Adjust source code
git -C clone/daepkg apply "$(cd "$(dirname "$0")" && pwd)/dae.patch"

# Adjust packages
cp -rf clone/daepkg/dae clone/daepkg/vmlinux-btf-builtin feeds/packages/net/
cp -rf clone/daepkg/luci-app-dae feeds/luci/applications/
cp -rf clone/daepkg/luci-lib-daeuniverse feeds/luci/libs/
