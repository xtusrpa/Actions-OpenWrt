#!/bin/bash

# 若自定义 feeds.conf.default 误指向了上游 openwrt/luci 主干，自动修正为 iStoreOS 22.03 匹配分支，避免 ucode/CMake 断层
sed -i 's|https://github.com/openwrt/luci.git.*|https://github.com/istoreos/luci.git;istoreos-22.03|g' feeds.conf.default
sed -i 's|https://github.com/coolsnowwolf/luci.*|https://github.com/istoreos/luci.git;istoreos-22.03|g' feeds.conf.default

# 清理可能存在的同名第三方源，避免版本冲突（openclash 已由工作流第 4.5 步直接克隆至 package 目录）
sed -i '/ddnsgo/d' feeds.conf.default
sed -i '/openclash/d' feeds.conf.default
sed -i '/mosdns/d' feeds.conf.default
sed -i '/homeproxy/d' feeds.conf.default
sed -i '/oaf/d' feeds.conf.default
sed -i '/adguardhome/d' feeds.conf.default
sed -i '/unblockmusic/d' feeds.conf.default

# 添加 iStoreOS 默认 feeds 未收录的第三方软件源
echo 'src-git homeproxy https://github.com/immortalwrt/homeproxy' >>feeds.conf.default
echo 'src-git oaf https://github.com/destan19/OpenAppFilter' >>feeds.conf.default
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >>feeds.conf.default
echo 'src-git unblockmusic https://github.com/UnblockNeteaseMusic/luci-app-unblockneteasemusic' >>feeds.conf.default
