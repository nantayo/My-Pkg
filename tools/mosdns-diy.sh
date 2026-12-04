#!/bin/bash

set -e

# Clone packages
git clone https://github.com/sbwml/luci-app-mosdns --single-branch --depth=1 clone/mosdns
git clone https://github.com/sbwml/v2ray-geodata --depth=1 clone/v2ray-geodata

# Adjust packages
rm -rf feeds/packages/net/mosdns feeds/packages/net/v2ray-geodata
cp -rf clone/mosdns/luci-app-mosdns feeds/luci/applications/
cp -rf clone/mosdns/geo2txt clone/mosdns/mosdns clone/v2ray-geodata feeds/packages/net/

sed -i "/-e cn -e apple -e 'geolocation-!cn'/s/-e 'geolocation-!cn'/-e 'geolocation-!cn' -e bing -e github/" feeds/luci/applications/luci-app-mosdns/root/usr/share/mosdns/mosdns.uc
grep -q -- "-e 'geolocation-!cn' -e bing -e github" feeds/luci/applications/luci-app-mosdns/root/usr/share/mosdns/mosdns.uc || { echo 'diy: failed to add Bing and GitHub GeoSite export to mosdns.uc'; exit 1; }

sed -i '/json_add_string "" "\/var\/mosdns\/geosite_geolocation-!cn.txt"/a\
	json_add_string "" "/var/mosdns/geosite_bing.txt"\
	json_add_string "" "/var/mosdns/geosite_github.txt"' feeds/luci/applications/luci-app-mosdns/root/etc/init.d/mosdns
grep -q 'geosite_bing.txt' feeds/luci/applications/luci-app-mosdns/root/etc/init.d/mosdns && grep -q 'geosite_github.txt' feeds/luci/applications/luci-app-mosdns/root/etc/init.d/mosdns || { echo 'diy: failed to add Bing and GitHub to geosite_no_cn'; exit 1; }
