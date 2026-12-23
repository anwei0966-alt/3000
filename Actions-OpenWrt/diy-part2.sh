#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# 1) 使用 sbwml 版 mosdns（5.3.4-r15，与 luci-app-mosdns 1.7.15 配套）
#    feeds install -a 时 packages feed 里已有同名 mosdns（5.3.3），会跳过 mosdnsui 的版本，
#    这里删掉 packages 版并手动补上 mosdnsui 的链接
rm -rf package/feeds/packages/mosdns feeds/packages/net/mosdns
if [ -d feeds/mosdnsui/mosdns ] && [ ! -e package/feeds/mosdnsui/mosdns ]; then
	ln -sfn ../../../feeds/mosdnsui/mosdns package/feeds/mosdnsui/mosdns
fi

# 2) 默认主题设为 Aurora（主题自带 30_luci-theme-aurora，这里再加一道保险）
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99zz-aurora-theme <<'THEME'
#!/bin/sh
uci get luci.themes.Aurora >/dev/null 2>&1 || uci set luci.themes.Aurora='/luci-static/aurora'
uci set luci.main.mediaurlbase='/luci-static/aurora'
uci commit luci
exit 0
THEME
chmod +x files/etc/uci-defaults/99zz-aurora-theme
