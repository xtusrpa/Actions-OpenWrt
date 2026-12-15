#!/bin/bash
#
# File name: istor-part1.sh (对应 YAML 中的 DIY_P1_SH)
# Description: iStoreOS DIY script part 1 (Before Update feeds)
#

# 1. 清理可能存在的同名旧源，防止重复报错
sed -i '/openclash/d' feeds.conf.default
sed -i '/adguardhome/d' feeds.conf.default
sed -i '/argon/d' feeds.conf.default
sed -i '/vlmcsd/d' feeds.conf.default

# 2. 添加第三方插件源（与 YAML 第 4.5 步二选一，若保留此处建议删掉 YAML 第 4.5 步）
echo 'src-git openclash https://github.com/vernesong/OpenClash' >> feeds.conf.default
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >> feeds.conf.default
echo 'src-git argon https://github.com/jerrykuku/luci-theme-argon' >> feeds.conf.default
echo 'src-git argon_config https://github.com/jerrykuku/luci-app-argon-config' >> feeds.conf.default

# 3. 补充 KMS 激活服务源码（确保 .config 中的 vlmcsd 能正常编译）
git clone --depth=1 https://github.com/cokebar/openwrt-vlmcsd.git package/vlmcsd
git clone --depth=1 https://github.com/cokebar/luci-app-vlmcsd.git package/luci-app-vlmcsd
