#!/bin/bash

set -e

# Clone packages
git clone https://github.com/daeuniverse/openwrt-packages --single-branch --depth=1 clone/daepkg

# Adjust packages
rm -rf feeds/luci/applications/luci-app-dae feeds/packages/net/dae
cp -rf clone/daepkg/luci-app-dae feeds/luci/applications/
cp -rf clone/daepkg/luci-lib-daeuniverse feeds/luci/libs/
cp -rf clone/daepkg/dae clone/daepkg/vmlinux-btf-builtin feeds/packages/net/

DAE_TAG="v$(sed -n 's/^PKG_VERSION:=//p' feeds/packages/net/dae/Makefile | sed 's/.*,//; s/)$//')"
git clone --recurse-submodules --depth=1 --branch "$DAE_TAG" https://github.com/daeuniverse/dae feeds/packages/net/dae/src

sed -i 's|^PKG_BUILD_DIR:=|PKG_BUILD_DEPENDS:=golang1.27/host\nPKG_BUILD_DIR:=|' feeds/packages/net/dae/Makefile
grep -q 'PKG_BUILD_DEPENDS:=golang1.27/host' feeds/packages/net/dae/Makefile || { echo 'diy: failed to inject golang build dep into dae Makefile'; exit 1; }

awk '{ print } index($0, "$(LN) ../v2ray/geosite.dat") { print "\t$(INSTALL_DIR) $(1)/lib/upgrade/keep.d"; print "\techo /etc/dae > $(1)/lib/upgrade/keep.d/dae" }' feeds/packages/net/dae/Makefile > feeds/packages/net/dae/Makefile.new && mv feeds/packages/net/dae/Makefile.new feeds/packages/net/dae/Makefile
grep -q 'keep.d/dae' feeds/packages/net/dae/Makefile || { echo 'diy: failed to add keep.d install line to dae Makefile'; exit 1; }
