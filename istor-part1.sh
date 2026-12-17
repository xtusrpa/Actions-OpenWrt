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

# 移除之前加的 autoreconf（它缺少 gl_LIBUNISTRING_OPTIONAL 宏会报错）
sed -i '/PKG_FIXUP:=autoreconf/d' feeds/packages/libs/gnutls/Makefile

# 在 gnutls configure 前直接把 automake 自带的 compile 和 missing 拷贝到 build-aux 目录
if [ -f feeds/packages/libs/gnutls/Makefile ]; then
  if ! grep -q "build-aux/compile" feeds/packages/libs/gnutls/Makefile; then
    sed -i '/define Build\/Prepare/a \
	$(call Build/Prepare/Default)\n\
	mkdir -p $(PKG_BUILD_DIR)/build-aux\n\
	cp -f /usr/share/automake-*/compile $(PKG_BUILD_DIR)/build-aux/compile 2>/dev/null || cp -f $(STAGING_DIR_HOST)/share/automake-*/compile $(PKG_BUILD_DIR)/build-aux/compile\n\
	cp -f /usr/share/automake-*/missing $(PKG_BUILD_DIR)/build-aux/missing 2>/dev/null || cp -f $(STAGING_DIR_HOST)/share/automake-*/missing $(PKG_BUILD_DIR)/build-aux/missing\n\
	chmod +x $(PKG_BUILD_DIR)/build-aux/compile $(PKG_BUILD_DIR)/build-aux/missing' feeds/packages/libs/gnutls/Makefile
  fi
fi

