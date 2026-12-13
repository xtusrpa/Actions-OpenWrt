#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-lede.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# 1. 修改默认 IP 地址为 192.168.88.252
sed -i 's/192.168.1.1/192.168.88.252/g' package/base-files/files/bin/config_generate

# 2. 修改路由器主机名称
sed -i 's/OpenWrt/xtusrpa-lede/g' package/base-files/files/bin/config_generate

# 3. 预置 OpenClash Meta (Mihomo) 核心 (x86_64)
mkdir -p files/etc/openclash/core
echo "Downloading Meta Core..."
wget -qO- https://raw.githubusercontent.com/vernesong/OpenClash/core/master/meta/clash-linux-amd64.tar.gz | tar xOvz > files/etc/openclash/core/clash_meta
chmod +x files/etc/openclash/core/clash*

# 4. 首次开机自动配置旁路由网关、DNS 及关闭 DHCP
mkdir -p files/etc/uci-defaults
cat << "EOF" > files/etc/uci-defaults/99-custom-network
#!/bin/sh

uci set network.lan.gateway='192.168.88.1'

uci add_list network.lan.dns='202.99.224.68'
uci add_list network.lan.dns='202.99.224.67'
uci add_list network.lan.dns='202.99.224.8'

uci set dhcp.lan.ignore='1'
uci commit dhcp
uci commit network

rm -f /etc/uci-defaults/99-custom-network
exit 0
EOF
chmod +x files/etc/uci-defaults/99-custom-network

# 5. 锁定 x86 架构内核版本为 6.6
sed -i 's/KERNEL_PATCHVER:=.*/KERNEL_PATCHVER:=6.6/g' target/linux/x86/Makefile
sed -i 's/KERNEL_TESTING_PATCHVER:=.*/KERNEL_TESTING_PATCHVER:=6.6/g' target/linux/x86/Makefile

# 6. 精准删除与 Linux 6.6.164 冲突的 Shortcut-FE 及修改 nf_flow_table_core.c 的补丁
rm -f target/linux/generic/hack-6.6/*shortcut-fe*.patch
rm -f target/linux/generic/pending-6.6/*shortcut-fe*.patch
grep -rl "nf_flow_table_core.c" target/linux/generic/hack-6.6/ target/linux/generic/pending-6.6/ | xargs -r rm -f
