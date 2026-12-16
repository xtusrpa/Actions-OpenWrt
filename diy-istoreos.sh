#!/bin/bash
# iStoreOS DIY Script Part 2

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
# 2. 第三方应用包清理 (已由 istor-part1.sh 通过 feeds 管理，清理同名残留避免冲突)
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
# 4. 兼容性修复（CMake 3.31 与 ucode 字节码预编译）
# =================================================================
mkdir -p staging_dir/host/bin
if [ -x /usr/local/bin/cmake ]; then
    ln -sf /usr/local/bin/cmake staging_dir/host/bin/cmake
fi

find feeds/luci -name "CMakeLists.txt" -exec sed -i 's/cmake_minimum_required(VERSION 3\.[3-9][0-9]*)/cmake_minimum_required(VERSION 3.26)/g' {} +

# 跳过新版 LuCI 的 ucode 字节码预编译，避免 iStoreOS 底座旧版 ucode 报错
sed -i 's/ucode -T.*mv "\$\$src.o" "\$\$src"/true/g' feeds/luci/luci.mk || true
