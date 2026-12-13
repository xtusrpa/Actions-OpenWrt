#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# 注释掉 LEDE 默认启用的 helloworld，避免与 OpenClash/HomeProxy 产生依赖冲突
sed -i 's/^src-git helloworld/#src-git helloworld/' feeds.conf.default

# 添加 OpenClash 源
echo 'src-git openclash https://github.com/vernesong/OpenClash' >>feeds.conf.default

# 添加 MosDNS 源（含 v2ray-geodata）
echo 'src-git mosdns https://github.com/sbwml/luci-app-mosdns' >>feeds.conf.default

# 添加 HomeProxy 源
echo 'src-git homeproxy https://github.com/immortalwrt/homeproxy' >>feeds.conf.default

# 添加 APP上网管理 (OpenAppFilter)
echo 'src-git oaf https://github.com/destan19/OpenAppFilter' >>feeds.conf.default

# 添加 AdGuardHome 源
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >>feeds.conf.default
