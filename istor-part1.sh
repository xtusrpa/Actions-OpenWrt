#!/bin/bash

# 无论原 feeds.conf.default 里的 luci 指向哪个仓库或分支，整行替换为 iStoreOS 官方适配分支
sed -i '/^src-git luci /c\src-git luci https://github.com/istoreos/luci.git;istoreos-22.03' feeds.conf.default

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

echo "=== 当前生效的 feeds.conf.default ==="
cat feeds.conf.default
