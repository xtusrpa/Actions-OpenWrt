#!/bin/bash

# 清理可能存在的同名第三方源（openclash 已由工作流第 4.5 步直接克隆至 package 目录）
sed -i '/ddnsgo/d' feeds.conf.default
sed -i '/openclash/d' feeds.conf.default
sed -i '/mosdns/d' feeds.conf.default
sed -i '/homeproxy/d' feeds.conf.default
sed -i '/oaf/d' feeds.conf.default
sed -i '/adguardhome/d' feeds.conf.default
sed -i '/unblockmusic/d' feeds.conf.default

# 仅在官方 istoreos-25.12 源末尾追加未收录的第三方插件源
echo 'src-git homeproxy https://github.com/immortalwrt/homeproxy' >>feeds.conf.default
echo 'src-git oaf https://github.com/destan19/OpenAppFilter' >>feeds.conf.default
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >>feeds.conf.default
echo 'src-git unblockmusic https://github.com/UnblockNeteaseMusic/luci-app-unblockneteasemusic' >>feeds.conf.default

echo "=== 当前生效的 feeds.conf.default ==="
cat feeds.conf.default

# 修复 gnutls-3.8.10 报错：cannot find required auxiliary files: compile missing
if [ -f feeds/packages/libs/gnutls/Makefile ]; then
    grep -q "PKG_FIXUP:=autoreconf" feeds/packages/libs/gnutls/Makefile || \
    sed -i '/include \$(INCLUDE_DIR)\/package.mk/a PKG_FIXUP:=autoreconf' feeds/packages/libs/gnutls/Makefile
fi

