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

# 清理可能存在的同名旧源，防止重复报错
sed -i '/openclash/d' feeds.conf.default
sed -i '/diskman/d' feeds.conf.default
sed -i '/unblockmusic/d' feeds.conf.default
sed -i '/oaf/d' feeds.conf.default
sed -i '/adguardhome/d' feeds.conf.default
sed -i '/argon/d' feeds.conf.default

# 添加 ImmortalWrt 官方源未收录或需最新版匹配的第三方插件源
echo 'src-git openclash https://github.com/vernesong/OpenClash' >>feeds.conf.default
echo 'src-git diskman https://github.com/lisaac/luci-app-diskman' >>feeds.conf.default
echo 'src-git unblockmusic https://github.com/UnblockNeteaseMusic/luci-app-unblockneteasemusic' >>feeds.conf.default
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >>feeds.conf.default
echo 'src-git argon https://github.com/jerrykuku/luci-theme-argon' >>feeds.conf.default
echo 'src-git argon_config https://github.com/jerrykuku/luci-app-argon-config' >>feeds.conf.default
