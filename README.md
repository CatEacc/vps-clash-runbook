# 介绍

最好用的 Clash / Mihomo 零泄露配置脚本，支持家宽链式代理与官方 mrs 规则集

# 特点

- 快速生成 (零缩进报错 mihomo-config.yaml)
- 无敌好用
- 零学习成本
- 简化所有流程
- 一键在 Linux / 软路由安装官方 Mihomo
- 兼容 Clash Verge Rev / Mihomo Party / FlClash / OpenClash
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

# 帮助

```text
使用方式:

  方式 1 (脚本生成):   运行 clash.sh 填入前置节点与可选家宽落地，一键吐出 mihomo-config.yaml
  方式 2 (直接模板):   下载 config.yaml 替换 proxies 节点信息后导入客户端
  方式 3 (现有订阅):   将 override.js 粘贴进 Clash Verge Rev / Mihomo Party 扩展脚本

推荐协议优先级 (Mihomo v1.19+):
  1. VLESS + raw + REALITY + Vision    主力前置机 / 极致低延迟
  2. Hysteria 2 + ports 20000-50000    弱网高丢包抗拥堵
  3. Shadowsocks-2022                  后端海外住宅家宽落地 (配合 dialer-proxy)

反馈问题: https://github.com/CatEacc/vps-clash-runbook/issues
频道 / 群: https://t.me/CatCryptoMaster · https://t.me/loorigroup
```
