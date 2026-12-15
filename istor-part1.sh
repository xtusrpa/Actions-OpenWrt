#!/bin/bash

# 清理可能存在的同名第三方源，避免版本冲突
sed -i '/ddnsgo/d' feeds.conf.default
sed -i '/openclash/d' feeds.conf.default
sed -i '/homeproxy/d' feeds.conf.default
sed -i '/oaf/d' feeds.conf.default
sed -i '/adguardhome/d' feeds.conf.default
sed -i '/unblockmusic/d' feeds.conf.default

# 添加 iStoreOS 默认 feeds 未收录的第三方软件源
echo 'src-git openclash https://github.com/vernesong/OpenClash' >>feeds.conf.default
echo 'src-git homeproxy https://github.com/immortalwrt/homeproxy' >>feeds.conf.default
echo 'src-git oaf https://github.com/destan19/OpenAppFilter' >>feeds.conf.default
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >>feeds.conf.default
echo 'src-git unblockmusic https://github.com/UnblockNeteaseMusic/luci-app-unblockneteasemusic' >>feeds.conf.default
