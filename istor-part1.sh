#!/bin/bash
sed -i '/openclash/d' feeds.conf.default
sed -i '/adguardhome/d' feeds.conf.default
sed -i '/argon/d' feeds.conf.default
sed -i '/ddns-go/d' feeds.conf.default

echo 'src-git openclash https://github.com/vernesong/OpenClash' >> feeds.conf.default
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >> feeds.conf.default
echo 'src-git argon https://github.com/jerrykuku/luci-theme-argon' >> feeds.conf.default
echo 'src-git argon_config https://github.com/jerrykuku/luci-app-argon-config' >> feeds.conf.default
echo 'src-git ddnsgo https://github.com/sirpdboy/luci-app-ddns-go' >> feeds.conf.default

git clone --depth=1 https://github.com/cokebar/openwrt-vlmcsd.git package/vlmcsd
git clone --depth=1 https://github.com/cokebar/luci-app-vlmcsd.git package/luci-app-vlmcsd
