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

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# 追加外部 feed：sbwml/luci-app-mosdns v5（锁定到 2026-12 的 v5 分支 HEAD：luci-app-mosdns 1.7.15 + mosdns 5.3.4-r15）
grep -q "luci-app-mosdns" feeds.conf.default || \
	echo 'src-git mosdnsui https://github.com/sbwml/luci-app-mosdns.git^a8a6caffe04167dbb17407a63463eb4ce7243873' >> feeds.conf.default

# 内置 Aurora 主题：该仓库根部就是单个包（Makefile 在根目录），不能直接当 feed 扫描，
# 这里作为本地包拷入 openwrt/package/extra/，等价于 feed 中的 luci-theme-aurora
if [ ! -d package/extra/luci-theme-aurora ]; then
	mkdir -p package/extra
	cp -r "$REPO_ROOT/extra-packages/luci-theme-aurora" package/extra/
fi
