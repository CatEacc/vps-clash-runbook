# 介绍

最好用的 Clash / Mihomo 零泄露配置脚本，支持家宽链式代理与官方 mrs 规则集

![vps-clash-runbook 零泄露 Fake-IP 与家宽链式覆写实拍](docs/clash_preview.png)

# 特点

- 快速生成 (零缩进报错 mihomo-config.yaml)
- 无敌好用
- 零学习成本
- 简化所有流程
- 一键在 Linux / 软路由安装官方 Mihomo
- 兼容 FlClash / Clash Party / Mihomo / OpenClash
- 原生支持 VLESS-REALITY Vision / Hy2 / SS-2022
- 内置 dialer-proxy 链式中转家宽架构
- 前置故障自动切备、后端家宽 IP 零漂移
- 零 DNS 泄露 Fake-IP 严格分流 (respect-rules)
- 全量官方二进制 .mrs 规则集 (内存降 80%+)
- 可选全局屏蔽 UDP 443 QUIC 保护家宽光猫
- 提供 config.yaml 完整模板与 override.js 覆写脚本
- 100% 明文可审计
- 还有更多...

# 设计理念

设计理念为：**零 DNS 泄露、链式不漂移、导入零报错**

网上很多 Clash 模板要么 DNS 配置混乱导致国内 ISP 抢答污染住宅画像，要么写死单前置机一挂就断网。

本仓库用官方 `.mrs` 规则集 + `Fake-IP` 防漏 + `dialer-proxy` 指向前置策略组，实现前置中转故障自动切备、后端家宽出口 IP 纹丝不动。

# 文档

门户与在线防漏自检：https://cateacc.github.io/

配置文件：[config.yaml](config.yaml) · [override.js](override.js) · [English](docs/README_EN.md)

原生双 ISP 家宽（美国 ATT / Verizon / 台湾 HiNet，合租/独享按需定制，私信看实测与报价）：https://t.me/yuanshenSHBot

# 安装

交互式生成零报错 YAML 或在 Linux / 软路由一键装 Mihomo：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/clash.sh)
```

> 还没买 VPS？自建机房推荐（含 AFF 官网同价）：[搬瓦工 BandwagonHost（优惠码 `BWHCGLUKKB` 立减 6.77%）](https://bandwagonhost.com/aff.php?aff=86554) · [DMIT 美西 / 亚太三网优化](https://www.dmit.io/aff.php?aff=27495)

# 分流模板与覆写直链

采用「国内直连 + AI / 流媒体强制锁代理 + 漏网兜底走代理」白名单分流，绝不拿国内 IP 试探直连海外站点：

- **完整配置模板**：[config.yaml](config.yaml)（直链：`https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/config.yaml`）
- **订阅全局覆写脚本**：[override.js](override.js)（直链：`https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/override.js`）

# 帮助

```text
使用方式:

  方式 1 (脚本生成):   运行 clash.sh 填入前置节点与可选家宽落地，一键吐出 mihomo-config.yaml
  方式 2 (直接模板):   下载 config.yaml 替换 proxies 节点信息后导入客户端
  方式 3 (现有订阅):   将 override.js 粘贴进 FlClash / Clash Party / Mihomo 覆写脚本

推荐协议优先级 (Mihomo v1.19+):
  1. VLESS + raw + REALITY + Vision    主力前置机 / 极致低延迟
  2. Hysteria 2 + ports 20000-50000    弱网高丢包抗拥堵
  3. Shadowsocks-2022                  后端海外住宅家宽落地 (配合 dialer-proxy)

反馈问题: https://github.com/CatEacc/vps-clash-runbook/issues
频道 / 群: https://t.me/CatCryptoMaster · https://t.me/loorigroup
```
