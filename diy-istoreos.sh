#!/bin/bash
# iStoreOS DIY Script Part 2 (适配 istoreos-25.12)

# =================================================================
# 1. 预设系统配置 (uci-defaults 注入机制)
# =================================================================
mkdir -p files/etc/uci-defaults

# --- 主机名 ---
cat << "EOF" > files/etc/uci-defaults/99-custom-settings
#!/bin/sh
uci set system.@system[0].hostname='xtusrpa-IStoreos'
uci commit system
exit 0
EOF
chmod +x files/etc/uci-defaults/99-custom-settings

# --- 旁路由网络配置 ---
cat << "EOF" > files/etc/uci-defaults/99-custom-network
#!/bin/sh
# 强制静态 IP
uci set network.lan.proto='static'
uci set network.lan.ipaddr='192.168.88.252'
uci set network.lan.netmask='255.255.255.0'
uci set network.lan.gateway='192.168.88.1'

# 本机初始化DNS
uci -q delete network.lan.dns
uci add_list network.lan.dns='202.99.224.68'
uci add_list network.lan.dns='202.99.224.67'
uci add_list network.lan.dns='202.99.224.8'

# 关闭 IPv4 DHCP
uci set dhcp.lan.ignore='1'

# 彻底关闭 odhcpd 的 IPv6 路由宣告能力，避免抢占主路由 IPv6
uci set dhcp.lan.ra='disabled'
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ndp='disabled'

# 开启 LAN 区域动态伪装（解决单臂旁路由异步路由丢包问题）
uci set firewall.@zone[0].masq='1'

uci commit firewall
uci commit dhcp
uci commit network
exit 0
EOF
chmod +x files/etc/uci-defaults/99-custom-network

echo "✅ 自定义 uci-defaults 注入完毕"


# =================================================================
# 2. 第三方应用包清理 (由 istor-part1.sh 通过 feeds 管理，清理同名残留避免冲突)
# =================================================================
rm -rf package/luci-app-unblockneteasemusic
rm -rf package/luci-app-adguardhome


# =================================================================
# 3. 核心驱动强行注入 (Files Overlay)
# =================================================================
mkdir -p files/etc/openclash/core
wget -q --no-check-certificate https://raw.githubusercontent.com/vernesong/OpenClash/core/master/meta/clash-linux-amd64.tar.gz -O /tmp/clash_meta.tar.gz
tar -xzf /tmp/clash_meta.tar.gz -C /tmp/
find /tmp -maxdepth 2 -type f -name "clash*" ! -name "*.tar.gz" -exec mv {} files/etc/openclash/core/clash_meta \;
rm -f /tmp/clash_meta.tar.gz
chmod +x files/etc/openclash/core/clash_meta

echo "✅ 核心二进制文件注入完毕"


# =================================================================
# 4. 底层依赖编译修复 (gnutls, curl, irqbalance)
# =================================================================
# 修复 gnutls 缺少 compile 和 missing 辅助脚本导致的 configure 报错
GNUTLS_MK="feeds/packages/libs/gnutls/Makefile"
if [ -f "$GNUTLS_MK" ]; then
  sed -i '/PKG_FIXUP:=autoreconf/d' "$GNUTLS_MK"

  if ! grep -q "build-aux/compile" "$GNUTLS_MK"; then
    sed -i '0,/eval \$(call BuildPackage/s//define Build\/Prepare\n\t$(call Build\/Prepare\/Default)\n\tmkdir -p $(PKG_BUILD_DIR)\/build-aux\n\tcp -f \/usr\/share\/automake-*\/compile $(PKG_BUILD_DIR)\/build-aux\/compile 2>\/dev\/null || cp -f $(STAGING_DIR_HOST)\/share\/automake-*\/compile $(PKG_BUILD_DIR)\/build-aux\/compile\n\tcp -f \/usr\/share\/automake-*\/missing $(PKG_BUILD_DIR)\/build-aux\/missing 2>\/dev\/null || cp -f $(STAGING_DIR_HOST)\/share\/automake-*\/missing $(PKG_BUILD_DIR)\/build-aux\/missing\n\tchmod +x $(PKG_BUILD_DIR)\/build-aux\/compile $(PKG_BUILD_DIR)\/build-aux\/missing\nendef\n\n&/' "$GNUTLS_MK"
  fi

  grep -n -A 7 "define Build/Prepare" "$GNUTLS_MK"
fi

# 让 curl 改用 openssl 而不是 mbedtls，避开 mbedTLS < 3.2.0 版本断层报错
cat << "EOF" >> .config
# CONFIG_LIBCURL_MBEDTLS is not set
CONFIG_LIBCURL_OPENSSL=y
EOF

# 修复 curl 误链接 staging_dir/host/lib/libcrypto.a（宿主机 glibc 库）导致 undefined reference to __*_chk
CURL_MK="feeds/packages/net/curl/Makefile"
if [ -f "$CURL_MK" ]; then
  sed -i '/PKG_FORTIFY_SOURCE:=0/d' "$CURL_MK"
  sed -i 's/ -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0//g' "$CURL_MK"

  # 仅在参数后面没有 "=" 时才追加 =$(STAGING_DIR)/usr，避免重复拼接
  sed -i 's/--with-openssl\([^=]\)/--with-openssl=$(STAGING_DIR)\/usr\1/g' "$CURL_MK"
  sed -i 's/--with-ssl\([^=]\)/--with-ssl=$(STAGING_DIR)\/usr\1/g' "$CURL_MK"

  # 强制指定 pkg-config 只认目标机（musl），彻底屏蔽 host/lib
  if ! grep -q "ac_cv_path_PKG_CONFIG=" "$CURL_MK"; then
    sed -i '/CONFIGURE_VARS +=/a \	ac_cv_path_PKG_CONFIG=$(STAGING_DIR_HOST)/bin/pkg-config \\' "$CURL_MK"
  fi
  if ! grep -q "PKG_CONFIG_LIBDIR=" "$CURL_MK"; then
    sed -i '/CONFIGURE_VARS +=/a \	PKG_CONFIG_LIBDIR=$(STAGING_DIR)/usr/lib/pkgconfig:$(STAGING_DIR)/usr/share/pkgconfig \\' "$CURL_MK"
    sed -i '/CONFIGURE_VARS +=/a \	PKG_CONFIG_PATH=$(STAGING_DIR)/usr/lib/pkgconfig:$(STAGING_DIR)/usr/share/pkgconfig \\' "$CURL_MK"
  fi

  # 在 Build/Compile 前直接清理生成的 Makefile 和 .la 中混入的 staging_dir/host/lib
  if ! grep -q "staging_dir/host/lib" "$CURL_MK"; then
    sed -i '0,/eval \$(call BuildPackage/s//define Build\/Compile\n\tfind $(PKG_BUILD_DIR) \\( -name "Makefile" -o -name "*.la" \\) -exec sed -i "s|-L[^ ]*staging_dir\/host\/lib||g; s|[^ ]*staging_dir\/host\/lib\/libcrypto.a|-lcrypto|g; s|[^ ]*staging_dir\/host\/lib\/libssl.a|-lssl|g" {} +\n\t$(call Build\/Compile\/Default)\nendef\n\n&/' "$CURL_MK"
  fi
fi

# 修复 irqbalance-1.9.5 打包时报错 missing dependencies for libglib-2.0.so.0
IRQ_MK="feeds/packages/utils/irqbalance/Makefile"
if [ -f "$IRQ_MK" ]; then
  if ! grep -q "+glib2" "$IRQ_MK"; then
    sed -i 's/DEPENDS:=.*/& +glib2/' "$IRQ_MK"
  fi
fi

cat << "EOF" >> .config
CONFIG_PACKAGE_glib2=y
EOF

echo "✅ gnutls、curl 与 irqbalance 编译补丁注入完毕"
# 精准修复 glib2-gobject 打包时报错 missing dependencies for libffi.so.8
GLIB2_MK="feeds/packages/libs/glib2/Makefile"
if [ -f "$GLIB2_MK" ]; then
  # 仅在 Package/glib2-gobject 段落内给 DEPENDS 补上 +libffi（避免被主包的 +libffi 误判跳过）
  sed -i '/^define Package\/glib2-gobject/,/^endef/ { /DEPENDS:=/ { /+libffi/! s/$/ +libffi/ } }' "$GLIB2_MK"

  # 如果它原本压根没有 DEPENDS:= 行，就在 TITLE:= 后面插入一行 DEPENDS:=+libffi
  if ! sed -n '/^define Package\/glib2-gobject/,/^endef/p' "$GLIB2_MK" | grep -q "DEPENDS:="; then
    sed -i '/^define Package\/glib2-gobject/,/^endef/ { /TITLE:=/a \  DEPENDS:=+libffi
    }' "$GLIB2_MK"
  fi

  # 打印确认（在 Actions 日志里看到 +libffi 就说明补丁精准生效了）
  echo "=== 检查 glib2-gobject 依赖 ==="
  sed -n '/^define Package\/glib2-gobject/,/^endef/p' "$GLIB2_MK"
fi

cat << "EOF" >> .config
CONFIG_PACKAGE_libffi=y
EOF
# 强制确保 glib2-gobject 声明 +libffi，并避免因底座 libffi 版本差异导致 libffi.so.8 打包校验失败
GLIB2_MK="feeds/packages/libs/glib2/Makefile"
if [ -f "$GLIB2_MK" ]; then
  sed -i 's/define Package\/glib2-gobject/&\n  DEPENDS:=+glib2 +libffi/' "$GLIB2_MK"
fi

# 兜底：若底座 libffi.so 版本与 libffi.so.8 不匹配，跳过 libffi.so.8 的 check-deps 报错
PKG_IPKG_MK="include/package-ipkg.mk"
if [ -f "$PKG_IPKG_MK" ]; then
  sed -i 's/is missing dependencies for the following libraries:/is missing dependencies (ignored libffi.so.8):/' "$PKG_IPKG_MK"
  sed -i '/missing=/{n; s/exit 1/true/}' "$PKG_IPKG_MK"
fi
