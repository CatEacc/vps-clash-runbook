<div align="center">

<img src="clash_banner.svg" alt="CatEacc vps-clash-runbook Banner" width="100%" />

<br />

[![Release](https://img.shields.io/github/v/release/CatEacc/vps-clash-runbook?style=flat-square&color=0ea5e9&label=Release)](https://github.com/CatEacc/vps-clash-runbook/releases)
[![Stars](https://img.shields.io/github/stars/CatEacc/vps-clash-runbook?style=flat-square&color=14b8a6&label=Stars)](https://github.com/CatEacc/vps-clash-runbook/stargazers)
[![Mihomo](https://img.shields.io/badge/Mihomo-v1.19.34-0ea5e9?style=flat-square)](https://github.com/MetaCubeX/mihomo/releases)
[![CI Check](https://img.shields.io/github/actions/workflow/status/CatEacc/vps-clash-runbook/ci.yml?style=flat-square&label=CI)](https://github.com/CatEacc/vps-clash-runbook/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-f59e0b?style=flat-square)](LICENSE)

<p>
  <a href="README.md"><b>中文文档</b></a> ·
  <a href="#quick-start"><b>Quick Start</b></a> ·
  <a href="#key-features"><b>Key Features</b></a> ·
  <a href="#faq"><b>FAQ</b></a> ·
  <a href="https://cateacc.github.io/"><b>Portal</b></a>
</p>

<sub><b>Production Clash / Mihomo (v1.19.34) zero-DNS-leak routing & residential-proxy chaining runbook</b> — Fake-IP architecture with <code>respect-rules: true</code>, official binary <code>.mrs</code> rulesets, <code>dialer-proxy</code> chaining for clean AI / streaming residential exits, plus interactive YAML generator and <code>override.js</code> script.</sub>

</div>

---

## Quick Start

Compatible with **Clash Verge Rev**, **Mihomo Party**, **FlClash**, **OpenClash (Meta)**, and **ShellCrash**.

Run the interactive generator (or install Mihomo v1.19.34 as a `systemd` service on Linux/soft-routers):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/clash.sh)
```

Or use the ready-to-import files directly:
- [`config.yaml`](config.yaml): Standalone Mihomo config template (fill in your node IP, UUID, and keys).
- [`override.js`](override.js): Global JavaScript override for Clash Verge Rev / Mihomo Party to inject zero-leak DNS and AI/residential routing into any existing subscription.

---

## Key Features

1. **Seamless Server Pairing**: Works out of the box with single-line Clash/Mihomo YAML nodes exported by [vps-xray-runbook](https://github.com/CatEacc/vps-xray-runbook) and [vps-singbox-runbook](https://github.com/CatEacc/vps-singbox-runbook) (`VLESS REALITY Vision`, `Hysteria2` with `ports` hopping & `fingerprint`/`pinSHA256`, `Shadowsocks-2022`).
2. **Client-Side `dialer-proxy` Chaining**: Route high-speed datacenter relays into clean dual-ISP residential exit nodes so AI (`OpenAI`, `Claude`, `Gemini`) and streaming traffic use pure residential IPs while normal browsing stays fast on datacenter nodes.
3. **Zero-DNS-Leak Fake-IP Architecture**: Strictly separates `proxy-server-nameserver`, `default-nameserver`, and `nameserver` with `respect-rules: true` to prevent local DNS leaks from polluting residential IP reputation.
4. **Official Binary `.mrs` Rulesets**: Uses MetaCubeX official `.mrs` binary rulesets (~80% lower memory footprint and near-instant startup compared to legacy YAML rules).
5. **Optional QUIC (`UDP 443`) Block**: Forces browsers to fall back cleanly to `TCP 443` to prevent home router NAT state-table exhaustion and ping spikes.

---

## FAQ

### Which server protocols work best with Mihomo / Clash Verge Rev?
`VLESS + TCP + REALITY (xtls-rprx-vision)` and `Hysteria2` (with certificate fingerprint pinning) have the best compatibility and lowest overhead in Mihomo. Note that Xray-exclusive `VLESS Encryption` requires Xray-based clients (such as v2rayN / Shadowrocket) rather than Mihomo.

### Why use `override.js` instead of editing subscriptions manually?
Subscriptions overwrite manual edits whenever they refresh. Applying [`override.js`](override.js) in Clash Verge Rev or Mihomo Party keeps your zero-DNS-leak Fake-IP setup and AI/residential routing rules intact across every subscription update.

---

## CatEacc Open-Source Suite

| Repository | Purpose |
| :--- | :--- |
| [CatEacc/vps-clash-runbook](https://github.com/CatEacc/vps-clash-runbook) | Clash / Mihomo / FlClash / Shadowrocket / v2rayN client setup & AI anti-leak rules |
| [CatEacc/vps-xray-runbook](https://github.com/CatEacc/vps-xray-runbook) | Xray-core & 3x-ui one-click deployment (`setup.sh` & `pure.sh`) |
| [CatEacc/vps-singbox-runbook](https://github.com/CatEacc/vps-singbox-runbook) | sing-box v1.14.8 zero-deprecation single-binary deployment (`singbox.sh`) |
| [CatEacc/vps-linux-tuning](https://github.com/CatEacc/vps-linux-tuning) | Linux kernel BBR + FQ tuning, anti-OOM buffers, and TCP 25 guard |
| [CatEacc/vps-ip-check](https://github.com/CatEacc/vps-ip-check) | Multi-database IP quality inspection, VPS leak audit, and Claude OTLP/Datadog telemetry check |
