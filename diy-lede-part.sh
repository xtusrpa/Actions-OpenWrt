#!/bin/bash

# 注释掉 LEDE 默认启用的 helloworld
sed -i 's/^src-git helloworld/#src-git helloworld/' feeds.conf.default

# 添加第三方软件源
echo 'src-git openclash https://github.com/vernesong/OpenClash' >>feeds.conf.default
echo 'src-git mosdns https://github.com/sbwml/luci-app-mosdns' >>feeds.conf.default
echo 'src-git homeproxy https://github.com/immortalwrt/homeproxy' >>feeds.conf.default
echo 'src-git oaf https://github.com/destan19/OpenAppFilter' >>feeds.conf.default
echo 'src-git adguardhome https://github.com/rufengsuixing/luci-app-adguardhome' >>feeds.conf.default
