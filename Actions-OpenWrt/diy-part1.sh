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

# 内置 Argon 主题（jerrykuku/luci-theme-argon v3.2.3，3.x 版主题与配置已合并为单包 luci-theme-argon）：
# 仓库根部就是包定义，直接拷入 openwrt/package/extra/ 作为本地包，优先于 feeds/luci 里的旧版 2.4.7
if [ ! -d package/extra/luci-theme-argon ]; then
	mkdir -p package/extra
	cp -r "$REPO_ROOT/extra-packages/luci-theme-argon" package/extra/
fi

# 内置 luci-app-trafficctl v2.4.1（YusDyr/luci-app-trafficctl）：前端 luci-app-trafficctl + 后端 trafficctl 两个包，
# 一起拷入 package/extra/ 作为本地包（25.12.2 的 feeds 中尚无此包）
for pkg in trafficctl luci-app-trafficctl; do
	if [ ! -d "package/extra/$pkg" ]; then
		mkdir -p package/extra
		cp -r "$REPO_ROOT/extra-packages/$pkg" package/extra/
	fi
done

# GitHub 网页上传会丢失可执行位，这里补回 trafficctl 的脚本权限
for f in \
	trafficctl/files/usr/sbin/trafficctl \
	trafficctl/files/www/cgi-bin/trafficctl-metrics \
	trafficctl/files/etc/init.d/trafficctl-cut \
	trafficctl/files/etc/init.d/trafficctl-history \
	trafficctl/files/etc/init.d/trafficctl-notify \
	trafficctl/files/etc/uci-defaults/80_trafficctl-notify \
	trafficctl/files-telegram/usr/libexec/trafficctl/trafficctl-telegram.uc \
	trafficctl/files-telegram/etc/init.d/trafficctl-telegram; do
	[ -f "package/extra/$f" ] && chmod +x "package/extra/$f"
done
