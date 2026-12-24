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
mkdir -p package/extra

# 追加外部 feed：sbwml/luci-app-mosdns v5（锁定到 2026-12 的 v5 分支 HEAD：luci-app-mosdns 1.7.15 + mosdns 5.3.4-r15）
grep -q "luci-app-mosdns" feeds.conf.default || \
	echo 'src-git mosdnsui https://github.com/sbwml/luci-app-mosdns.git^a8a6caffe04167dbb17407a63463eb4ce7243873' >> feeds.conf.default

# 1) 内置 Argon 主题（jerrykuku/luci-theme-argon v3.2.3，3.x 版主题与配置合并为单包 luci-theme-argon）
#    本地有 extra-packages/luci-theme-argon 就直接用；否则在云端直接下载固定 tag 的源码包（免去网页上传上百个文件）
if [ -d "$REPO_ROOT/extra-packages/luci-theme-argon" ]; then
	cp -r "$REPO_ROOT/extra-packages/luci-theme-argon" package/extra/
else
	tmp="$(mktemp -d)"
	curl -fsSL "https://github.com/jerrykuku/luci-theme-argon/archive/refs/tags/v3.2.3.tar.gz" | tar -xz -C "$tmp"
	cp -r "$tmp"/*/ package/extra/luci-theme-argon
	rm -rf "$tmp"
fi

# 2) 内置 luci-app-trafficctl v2.4.1（YusDyr/luci-app-trafficctl，commit 7846e53）：
#    前端 luci-app-trafficctl + 后端 trafficctl 两个包；25.12.2 feeds 中尚无此包。
#    本地有骨架目录就直接拷贝，否则云端下载固定 commit 的源码包，只取这两个包目录
if [ -d "$REPO_ROOT/extra-packages/luci-app-trafficctl" ] && [ -d "$REPO_ROOT/extra-packages/trafficctl" ]; then
	cp -r "$REPO_ROOT/extra-packages/trafficctl" "$REPO_ROOT/extra-packages/luci-app-trafficctl" package/extra/
else
	tmp="$(mktemp -d)"
	curl -fsSL "https://github.com/YusDyr/luci-app-trafficctl/archive/7846e53ccfc5fac9527b002e400ef113c4566702.tar.gz" | tar -xz -C "$tmp"
	cp -r "$tmp"/*/trafficctl "$tmp"/*/luci-app-trafficctl package/extra/
	rm -rf "$tmp"
fi

# 3) GitHub 网页上传会丢失可执行位，这里补回 trafficctl 的脚本权限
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
