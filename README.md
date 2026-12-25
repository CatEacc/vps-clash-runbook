> [!NOTE]
> **规则维护迁移公告**：四端（v2rayN / Shadowrocket 小火箭 / Mihomo / Clash）AI 防封分流规则已统一收口至主库 [**CatEacc/vps-ip-check**](https://github.com/CatEacc/vps-ip-check) 持续维护。本仓库保留原有 `override.js`、`config.yaml`、`clash.sh` 与 `shadowrocket.conf` 直链不断链，老用户可继续正常使用，新配置请直接前往 [`CatEacc/vps-ip-check`](https://github.com/CatEacc/vps-ip-check)。

# 介绍

**Clash / Mihomo & Shadowrocket（小火箭）** 零 DNS 泄露配置生成脚本与防封规则模板，原生支持 **前置中转 + 家宽落地链式代理（`dialer-proxy`）**，兼容 `FlClash` / `Clash Party` / `Mihomo` / `OpenClash` / `Shadowrocket`。

![vps-clash-runbook 零泄露 Fake-IP 与家宽链式覆写实拍](docs/clash_preview.png)

# 纯新手 3 步零报错上手（3 种用法任选）

### 第 1 步：选一种最适合你的方式

**方式 A（推荐）：用脚本自动生成零缩进报错的 `mihomo-config.yaml`，或在 Linux / 软路由一键装 Mihomo：**

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/clash.sh)
```

**方式 B：已有现成订阅，直接给 FlClash / Clash Party 挂全局覆写脚本：**

- 复制覆写直链粘贴进客户端「覆写 / Override」：`https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/override.js`（查看源码：[override.js](override.js)）

**方式 C：手写党直接拿完整模板替换 `proxies` 节点：**

- 完整模板直链：`https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/config.yaml`（查看源码：[config.yaml](config.yaml)）

**方式 D：iPhone / iPad 小火箭（Shadowrocket）零泄露配置与规则集：**

- 完整防漏配置直链（小火箭 -> 配置 -> 右上角 `+` -> 粘贴链接 -> 使用配置）：`https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/shadowrocket.conf`（源码：[shadowrocket.conf](shadowrocket.conf)）
- 也可单独引用规则集：AI + KYC 高优白名单 [rules/ai-antileak.list](rules/ai-antileak.list) · WebRTC STUN 防护 [rules/webrtc-guard.list](rules/webrtc-guard.list)（注：iPhone 建议同时关闭 Wi-Fi 详情里的「限制 IP 地址跟踪」）

> 还没买 VPS？自建机房推荐（含 AFF 官网同价）：[搬瓦工 BandwagonHost（优惠码 `BWHCGLUKKB` 立减 6.77%）](https://bandwagonhost.com/aff.php?aff=86554) · [DMIT 美西 / 亚太三网优化](https://www.dmit.io/aff.php?aff=27495)
>
> 需要原生双 ISP 家宽（美国 ATT / Verizon / 台湾 HiNet）或技术支持？联系 [@yuanshenSHBot](https://t.me/yuanshenSHBot)。

### 第 2 步：导入客户端并开启防漏设置

- 把生成的 `mihomo-config.yaml` 导入 `FlClash` / `Clash Party` / `OpenClash`，默认已内置 **Fake-IP 零 DNS 泄露** 与 **白名单分流（国内直连、AI 与流媒体强锁代理、漏网兜底走代理）**。
- 如果你有后端住宅家宽节点，脚本会自动用 `dialer-proxy` 指向前置策略组——前置中转机挂了会自动切备用前置，后端家宽出口 IP 纹丝不动。

### 第 3 步：跑一次在线防漏自检确认生效

- 导入启用后，打开 [**100 分网络防泄漏在线自检**](https://cateacc.github.io/check.html) 确认出口 IP、DNS 和 WebRTC 均无国内泄露即可正常使用。

# 核心特点

- **零 DNS 泄露 Fake-IP 架构**：严格 `respect-rules` 分流，彻底杜绝国内运营商抢答污染住宅 IP 画像。
- **前置故障自动切备、家宽 IP 零漂移**：通过 `dialer-proxy` 绑定前置中转策略组，不把链式代理写死在单台机器上。
- **全量官方二进制 `.mrs` 规则集**：相比传统明文大规则列表，客户端与软路由内存占用直降 80%+。
- **主流协议全兼容（Mihomo v1.19+）**：原生支持 `VLESS-REALITY Vision`、`Hysteria 2` 端口跳跃与 `Shadowsocks-2022` 后端家宽落地，并可选全局屏蔽 `UDP 443 QUIC`。
- **100% 明文可审计**：脚本、模板与覆写 JS 全公开，直接导入零缩进报错。

# 文档与在线工具

- **核心配置文件**：[config.yaml](config.yaml) · [override.js](override.js) · [shadowrocket.conf](shadowrocket.conf) · [rules/ai-antileak.list](rules/ai-antileak.list)
- **30 秒客户端上手指南**：[https://cateacc.github.io/start.html](https://cateacc.github.io/start.html)
- **开源总门户与 100 分在线自检**：[https://cateacc.github.io/](https://cateacc.github.io/) · [在线防漏自检](https://cateacc.github.io/check.html)
- **多语言文档**：[English](docs/README_EN.md)

# 帮助

```text
推荐协议优先级 (Mihomo v1.19+):
  1. VLESS + raw + REALITY + Vision    主力前置机 / 极致低延迟
  2. Hysteria 2 + ports 20000-50000    弱网高丢包抗拥堵
  3. Shadowsocks-2022                  后端海外住宅家宽落地 (配合 dialer-proxy)

反馈问题: https://github.com/CatEacc/vps-clash-runbook/issues
频道 / 群: https://t.me/CatCryptoMaster · https://t.me/loorigroup
```
