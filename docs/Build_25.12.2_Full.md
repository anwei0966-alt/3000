# 用 GitHub Actions 编译 ImmortalWrt v25.12.2 完整包（TR3000 512MB 硬改版）

本仓库在原 `zhuannn/cudy-tr3000-512` 基础上增加了 **ImmortalWrt v25.12.2 + 自用完整包** 的云端编译配置，机型仍为 `cudy_tr3000-512mb-v1`（硬改 512MB Flash）。

## 一、相对原仓库改了什么

| 文件 | 改动 |
|---|---|
| `.github/workflows/immortalwrt-builder.yml` | 工作流改名 `ImmortalWrt Builder Full (v25.12.2)`；`REPO_BRANCH` 从 `v24.10.4` 改为 `v25.12.2`；`CONFIG_FILE` 指向 `openwrt-mod/config/full.config` |
| `openwrt-mod/config/full.config` | 新增：512MB 机型 + 完整软件包清单经 `make defconfig` 展开后的完整配置 |
| `Actions-OpenWrt/diy-part1.sh` | 追加 `mosdnsui` feed（`sbwml/luci-app-mosdns` v5，锁定 commit `a8a6caf`）；把 `extra-packages/luci-theme-aurora` 拷入 `openwrt/package/extra/` |
| `Actions-OpenWrt/diy-part2.sh` | 用 sbwml 版 `mosdns 5.3.4-r15` 替换 packages feed 的 5.3.3；写入 `files/etc/uci-defaults/99zz-aurora-theme` 将默认主题设为 Aurora |
| `extra-packages/luci-theme-aurora/` | 新增：Aurora 主题 1.4.4（20261209，eamonxg/luci-theme-aurora `1e0488f`）源码，作为本地包编入固件 |
| 其余（`uboot-mod/`、`openwrt-mod/*.mk`、`*.dts`、`uboot-builder.yaml` 等） | 未改动；512MB 的 DTS/mk 在 v25.12.2 上可直接套用（上游 `mt7981b-cudy-tr3000-v1.dtsi` 未变） |

> Aurora 主题仓库的 `Makefile` 位于仓库根目录（单包仓库），直接写成 `src-git` feed 会导致 `scan.mk` 解析失败，因此改为本地包方式放入 `package/extra/`。
>
> `feeds install -a` 时 packages feed 已有同名 `mosdns`，会跳过 mosdnsui 的版本，所以 `diy-part2.sh` 里删除 packages 版并手动补上 `package/feeds/mosdnsui/mosdns` 链接。

## 二、固件内置内容

- **目标**：`mediatek/filogic` → `cudy_tr3000-512mb-v1`（默认管理地址 `192.168.1.1`）
- **系统默认**：ImmortalWrt v25.12.2（apk 包管理）、`default-settings-chn`（北京时间 / 国内 NTP / 中文默认）
- **中文界面**：`luci-i18n-base / firewall / package-manager / attendedsysupgrade / ttyd / upnp / mosdns` 的 `zh-cn`
- **主题 / 终端 / 服务**：`luci-theme-aurora`（默认主题）、`luci-app-ttyd`、`luci-app-upnp` + `miniupnpd-nftables`、`luci-app-attendedsysupgrade`
- **USB 上网卡（MEIG 5G 等）**：`kmod-usb-net-cdc-ether / rndis / ipheth / cdc-ncm / cdc-mbim / qmi-wwan`、`kmod-usb-serial-option / wwan`、`uqmi`、`umbim`、`usb-modeswitch`、`comgt`、`luci-proto-qmi / mbim / ncm / 3g`
- **USB 存储**：`kmod-usb-storage`、`kmod-fs-vfat / exfat / ntfs3`
- **DNS / 代理**：`luci-app-adguardhome`（adguardhome 0.107.78）、`luci-app-mosdns`（1.7.15）+ `mosdns 5.3.4-r15` + `geo2txt`、`luci-app-openclash`（0.47.156）
- **工具**：`bind-dig`、`curl`、`htop`（bash / ruby / ruby-yaml / unzip / ip-full / kmod-tun / kmod-nft-tproxy / kmod-inet-diag 等随依赖自动带入）

OpenClash 内核（Meta/Mihomo 等）不在固件内，首次使用需在 LuCI 的 OpenClash 插件设置里在线下载。
AdGuardHome / MosDNS 的配置文件与规则同样需要在刷机后写入（或从旧机备份恢复）。

## 三、已做的本地校验

- 在干净克隆的 `immortalwrt v25.12.2` 上套用 512MB 的 `.mk` 与 `.dts`，执行 `./scripts/feeds update -a && ./scripts/feeds install -a`、放入 Aurora 本地包、按 `diy-part2.sh` 替换 mosdns；
- `make defconfig` 无告警通过：`full.config` 请求的 41 个配置项全部 `=y`，最终解析出 894 个 `=y` 配置；`dtsi` 引用、设备符号 `cudy_tr3000-512mb-v1`、各依赖（`dnsmasq-full`、`luci-compat`、`ruby-yaml`、`v2ray-geoip/geosite` 等）均正常解析；
- 完整编译未在本地执行（本机仅 2 核 / 4GB / 10GB 磁盘，跑不动内核与工具链），由 GitHub Actions 的 Ubuntu 22.04 runner 完成，首次运行即真实编译验证。

## 四、使用方法（GitHub Actions）

1. **推到自己的 GitHub 仓库**
   - 在 GitHub 新建一个空仓库（Public / Private 均可），不要勾选初始化 README。
   - 在解压后的本目录（已含 git 提交历史）执行：
     ```bash
     git remote set-url origin https://github.com/<你的用户名>/<仓库名>.git
     git push -u origin main
     ```
     推送需要 GitHub 账号凭据（HTTPS 用 Personal Access Token，或 `gh auth login` 后用 `gh repo create --source . --push`）。

2. **确认权限**
   仓库 `Settings → Actions → General → Workflow permissions` 选择 **Read and write permissions**（工作流里虽然声明了 `permissions: contents: write`，账号/组织若把默认权限锁成只读需要在此放开），否则最后创建 Release 一步会 403。

3. **触发编译**
   进入仓库 `Actions` 页，左侧选 **ImmortalWrt Builder Full (v25.12.2)**，点 `Run workflow` → `Run workflow`。
   首次约 **1.5–3 小时**（含工具链、内核、Go 程序 adguardhome/mosdns、ruby 等的编译）；工作流带 ccache 缓存，后续重跑会快很多。免费账号私有仓库每月 2000 分钟额度，Public 仓库不限。

4. **下载产物**
   - 成功后仓库 **Releases** 会出现 `immortalwrt-v25.12.2-<日期时间>`，包含：
     - `immortalwrt-mediatek-filogic-cudy_tr3000-512mb-v1-squashfs-sysupgrade.bin`（刷机用）
     - `immortalwrt-mediatek-filogic-cudy_tr3000-512mb-v1-initramfs-kernel.bin`
     - `kmod.tar.gz`（本次编译产出的全部 kmod .apk，按需备用）
   - `Actions` 运行的 Artifacts 里也有 `ImmortalWrt_firmware_*` 压缩包。

## 五、刷机提醒

- **仅适用于已硬改 512MB Flash 并刷入多分区 U-Boot（能选 `mod-490` 布局）的 TR3000**；原装 128MB 机器严禁刷入。
- U-Boot 不需要重刷：本仓库 `UBoot-202601011444` 的多分区 U-Boot 未受系统版本变化影响。
- 在 U-Boot 中选择 `mod-490` 布局后刷入 `squashfs-sysupgrade.bin`。
- 从旧固件（如原仓库 v24.10.6）升级：设备名均为 `cudy_tr3000-512mb-v1`，但跨 24.10 → 25.12 且包管理器由 opkg 变 apk，**建议不保留配置刷入**，进系统后重新配置；若要迁移，可手工恢复 `/etc/config/*`、`/etc/openclash/1.yaml`、`/etc/adguardhome/adguardhome.yaml`、`/etc/mosdns/` 等备份并检查语法。
- 自编译固件的内核 vermagic 与 ImmortalWrt 官方源不一致：只保证固件内置的包可用；后续若要从官方源安装内核模块可能报错，需要用本仓库 `kmod.tar.gz` 里的包或重新编译。

## 六、如何调整软件包

编辑 `openwrt-mod/config/full.config`（它是 defconfig 展开后的完整配置）：

- 增加包：找到对应 `CONFIG_PACKAGE_<name>`，把 `# CONFIG_PACKAGE_<name> is not set` 改成 `=y`（或直接按字母序补一行 `CONFIG_PACKAGE_<name>=y`）；
- 若新增包有未满足的依赖，提交前最好在 Linux 上跑一遍 `make defconfig` 检查（或直接推上去让 Actions 报错后看日志）；
- 删除包：把 `=y` 改回 `# ... is not set` 或直接删除该行。
