#!/bin/bash
# ==============================================================================
# CatEacc 生产级 Clash (Mihomo v1.19.34) 一键生成配置 & Linux 部署脚本
# 仓库: https://github.com/CatEacc/vps-clash-runbook
# 配套服务端: https://github.com/CatEacc/vps-xray-runbook
# ==============================================================================

set -euo pipefail
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$PATH"
trap 'rm -rf /tmp/mihomo-dl /etc/mihomo/config.yaml.new' EXIT

MIHOMO_VERSION="v1.19.34"
OS_INFO=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-Linux}" || uname -s)
ARCH_INFO=$(uname -m)

ESC="$(printf '\033')"
R="${ESC}[0m"
B="${ESC}[1m"
SKY="${ESC}[38;5;39m"
CYAN="${ESC}[38;5;51m"
GREEN="${ESC}[38;5;46m"
YELLOW="${ESC}[38;5;220m"
PINK="${ESC}[38;5;205m"
WHITE="${ESC}[1;97m"
DIM="${ESC}[38;5;245m"

print_cateacc_logo() {
    awk -v stops="103,232,249;56,189,248;59,130,246;244,63,94;251,146,60;253,224,71" -v esc="$ESC" -v rs="$R" -v bd="$B" '
    BEGIN {
        n = split(stops, arr, ";")
        for (i = 1; i <= n; i++) {
            split(arr[i], rgb, ",")
            sr[i] = rgb[1]; sg[i] = rgb[2]; sb[i] = rgb[3]
        }
    }
    {
        line = $0
        len = length(line)
        printf "  %s", bd
        for (j = 1; j <= len; j++) {
            ch = substr(line, j, 1)
            if (ch == " ") { printf " "; continue }
            t = (j - 1) / 41.0
            if (t > 1) t = 1
            pos = t * (n - 1) + 1
            idx = int(pos)
            if (idx >= n) idx = n - 1
            f = pos - idx
            r = int(sr[idx] + (sr[idx+1] - sr[idx]) * f + 0.5)
            g = int(sg[idx] + (sg[idx+1] - sg[idx]) * f + 0.5)
            b = int(sb[idx] + (sb[idx+1] - sb[idx]) * f + 0.5)
            printf "%s[38;2;%d;%d;%dm%s", esc, r, g, b, ch
        }
        printf "%s\n", rs
    }
    ' <<'BANNER'
   ______      __  ______               
  / ____/___ _/ /_/ ____/___ ___________
 / /   / __ `/ __/ __/ / __ `/ ___/ ___/
/ /___/ /_/ / /_/ /___/ /_/ / /__/ /__  
\____/\__,_/\__/_____/\__,_/\___/\___/  
BANNER
}

yaml_quote() {
    local esc
    esc=$(printf '%s' "$1" | tr -d '\r\n' | sed 's/\\/\\\\/g; s/"/\\"/g')
    printf '"%s"' "$esc"
}

clean_host() {
    local h
    h=$(printf "%s" "$1" | tr -d '[:space:]')
    [[ "$h" == *"://"* ]] && h="${h#*://}"
    h="${h%%[/?#]*}"
    [[ "$h" == *"@"* ]] && h="${h##*@}"
    if [[ "$h" =~ ^\[.*\](\:[0-9]+)?$ ]]; then
        h="${h#\[}"
        h="${h%%\]*}"
    elif [[ "$h" =~ ^[^:]+:[0-9]+$ ]]; then
        h="${h%:*}"
    fi
    printf "%s" "$h"
}

prompt_required() {
    local prompt_text="$1" val=""
    while [ -z "$val" ]; do
        if ! read -rp "$prompt_text" val; then
            echo "  [错误] 输入流已结束 (EOF)，脚本退出。" >&2
            return 1
        fi
        val=$(printf '%s' "$val" | tr -d '\r\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
        [ -z "$val" ] && echo "  [提示] 此项不能为空，请重新输入。" >&2
    done
    printf '%s' "$val"
}

prompt_host() {
    local prompt_text="$1" raw="" h=""
    while [ -z "$h" ]; do
        raw=$(prompt_required "$prompt_text")
        h=$(clean_host "$raw")
        [ -z "$h" ] && echo "  [提示] 主机地址格式无效，请重新输入 IP 或域名。" >&2
    done
    printf '%s' "$h"
}

validate_port() {
    local p="$1" def="$2"
    if [[ "$p" =~ ^[0-9]+$ ]] && [ "$p" -ge 1 ] && [ "$p" -le 65535 ]; then
        echo "$p"
    else
        echo "  [提示] 端口 '${p}' 非法，已使用默认端口 ${def}" >&2
        echo "$def"
    fi
}

MODE="${1:-}"
if [ -z "$MODE" ]; then
    clear 2>/dev/null || true
    printf '\n'
    print_cateacc_logo
    printf '\n'
    printf "  ${CYAN}猫e/acc (CatEacc)${R} ${DIM}· Clash (Mihomo ${MIHOMO_VERSION}) 一键配置与部署脚本${R}\n"
    printf "  ${GREEN}──────────────────────────────────────────────────────────${R}\n"
    printf "  ${SKY}System:${R}   ${GREEN}${OS_INFO} (${ARCH_INFO})${R}\n"
    printf "  ${SKY}GitHub:${R}   ${CYAN}https://github.com/CatEacc/vps-clash-runbook${R}\n"
    printf "  ${SKY}Channel:${R}  ${CYAN}https://t.me/CatCryptoMaster${R}\n"
    printf "  ${GREEN}──────────────────────────────────────────────────────────${R}\n\n"
    printf "  ${WHITE}请选择功能：${R}\n"
    printf "  ${GREEN}[1]${R} ${WHITE}一键生成 Mihomo config.yaml 配置文件${R} ${CYAN}★ 推荐 · 零缩进报错${R}\n"
    printf "      ${DIM}交互式填入前置节点 (REALITY Vision / Hy2) + 可选家宽链式代理 (SS-2022)${R}\n"
    printf "  ${GREEN}[2]${R} ${WHITE}Linux / 软路由一键安装 Mihomo ${MIHOMO_VERSION} 客户端服务${R} ${PINK}· systemd 自启${R}\n"
    printf "      ${DIM}自动适配 AVX2/兼容内核 + 原子更新二进制 + 加载 /etc/mihomo/config.yaml${R}\n\n"
    read -rp "$(printf "${YELLOW}  请输入功能编号 [1-2] (回车默认 1): ${R}")" MODE
    MODE="${MODE:-1}"
fi

generate_config() {
    local out_file="$1"
    local def_tun="${2:-true}"
    echo ""
    printf "  ${CYAN}--- 第 1 步：配置前置节点（机房优化机）---${R}\n"
    printf "  1) VLESS + REALITY + Vision（全平台通吃，推荐）\n"
    printf "  2) Hysteria 2 + 端口跳跃\n"
    read -rp "  请选择前置节点协议 [1-2] (回车默认 1): " P_TYPE
    P_TYPE="${P_TYPE:-1}"

    local PROXY_BLOCK=""
    local RELAY_NAME=""

    if [ "$P_TYPE" = "1" ]; then
        RELAY_NAME="Relay-REALITY-Vision"
        R_HOST=$(prompt_host "  前置机 IP 或域名: ")
        read -rp "  前置机端口 (回车默认 443): " R_PORT || R_PORT=""
        R_PORT=$(validate_port "${R_PORT:-443}" 443)
        while true; do
            raw_uuid=$(prompt_required "  VLESS UUID: ")
            R_UUID=$(printf "%s" "$raw_uuid" | tr -d '[:space:]')
            if [[ "$R_UUID" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
                break
            fi
            echo "  [提示] UUID 格式不合法（需标准 36 位 UUID），请重新输入。" >&2
        done
        raw_pbk=$(prompt_required "  REALITY Public Key (pbk): ")
        R_PBK=$(printf "%s" "$raw_pbk" | tr -d '[:space:]')
        while true; do
            if ! read -rp "  REALITY Short ID (sid，可留空): " R_SID; then
                echo "  [错误] 输入流已结束 (EOF)，脚本退出。" >&2
                exit 1
            fi
            R_SID=$(printf "%s" "$R_SID" | tr -d '[:space:]')
            if [[ "$R_SID" =~ ^[0-9a-fA-F]{0,16}$ ]]; then
                break
            fi
            echo "  [提示] Short ID 仅允许 0-16 位十六进制字符 (0-9a-f)，请重新输入。" >&2
        done
        echo "  请选择 REALITY SNI (须与服务端完全一致)："
        echo "    1) addons.mozilla.org （推荐：纯海外无国内 CDN）"
        echo "    2) www.gentoo.org     （纯海外无国内 CDN）"
        echo "    3) 手动输入自定义域名"
        read -rp "  请输入选项 [1-3] (回车默认 1): " SNI_OPT || SNI_OPT=""
        case "${SNI_OPT:-1}" in
            1) R_SNI="addons.mozilla.org" ;;
            2) R_SNI="www.gentoo.org" ;;
            3)
                read -rp "  -> 请输入自定义 SNI: " SNI_CUSTOM || SNI_CUSTOM=""
                R_SNI=$(clean_host "${SNI_CUSTOM:-addons.mozilla.org}")
                R_SNI="${R_SNI:-addons.mozilla.org}"
                ;;
            *) R_SNI="addons.mozilla.org" ;;
        esac

        PROXY_BLOCK="  - name: \"${RELAY_NAME}\"
    type: vless
    server: $(yaml_quote "$R_HOST")
    port: ${R_PORT}
    uuid: $(yaml_quote "$R_UUID")
    network: tcp
    tls: true
    udp: true
    flow: xtls-rprx-vision
    servername: $(yaml_quote "$R_SNI")
    reality-opts:
      public-key: $(yaml_quote "$R_PBK")
      short-id: $(yaml_quote "$R_SID")
      support-x25519mlkem768: true
    client-fingerprint: chrome"
    else
        RELAY_NAME="Relay-Hy2-Hopping"
        R_HOST=$(prompt_host "  前置机 IP 或域名: ")
        read -rp "  Hysteria 2 端口 (回车默认 8443): " R_PORT || R_PORT=""
        R_PORT=$(validate_port "${R_PORT:-8443}" 8443)
        read -rp "  端口跳跃范围 (回车默认 20000-50000，填 none 关闭): " R_MPORT || R_MPORT=""
        R_MPORT=$(printf "%s" "${R_MPORT:-20000-50000}" | tr -d '[:space:]' | tr ':' '-')
        R_MPORT_LOW=$(printf "%s" "$R_MPORT" | tr '[:upper:]' '[:lower:]')
        R_PASS=$(prompt_required "  Hysteria 2 密码: ")
        read -rp "  SNI (回车默认 www.bing.com): " R_SNI || R_SNI=""
        R_SNI=$(clean_host "${R_SNI:-www.bing.com}")
        R_SNI="${R_SNI:-www.bing.com}"
        read -rp "  证书 SHA256 指纹 (正规证书留空): " R_FP || R_FP=""
        R_FP=$(printf "%s" "$R_FP" | tr -d '[:space:]')
        R_FP="${R_FP#*=}"

        PROXY_BLOCK="  - name: \"${RELAY_NAME}\"
    type: hysteria2
    server: $(yaml_quote "$R_HOST")
    port: ${R_PORT}"
        if [ "$R_MPORT_LOW" != "none" ]; then
            if [[ "$R_MPORT" =~ ^([0-9]+)-([0-9]+)$ ]] && [ "${BASH_REMATCH[1]}" -ge 1 ] && [ "${BASH_REMATCH[2]}" -le 65535 ] && [ "${BASH_REMATCH[1]}" -le "${BASH_REMATCH[2]}" ]; then
                PROXY_BLOCK="${PROXY_BLOCK}
    ports: $(yaml_quote "$R_MPORT")"
            else
                echo "  [提示] 端口跳跃范围 '${R_MPORT}' 非法，已使用默认范围 20000-50000" >&2
                PROXY_BLOCK="${PROXY_BLOCK}
    ports: \"20000-50000\""
            fi
        fi
        PROXY_BLOCK="${PROXY_BLOCK}
    password: $(yaml_quote "$R_PASS")
    sni: $(yaml_quote "$R_SNI")"
        if [ -n "$R_FP" ]; then
            PROXY_BLOCK="${PROXY_BLOCK}
    skip-cert-verify: true
    fingerprint: $(yaml_quote "$R_FP")"
        fi
    fi

    echo ""
    read -rp "  是否通过 dialer-proxy 链式中转后端海外家宽 (SS-2022)？[y/N]: " USE_RES || USE_RES="n"
    USE_RES="${USE_RES:-n}"
    local RES_NAME=""
    if [[ "$USE_RES" =~ ^[Yy]$ ]]; then
        RES_NAME="Residential-ISP-Landing"
        RES_HOST=$(prompt_host "  -> 家宽机 IP: ")
        read -rp "  -> 家宽机 SS-2022 端口 (回车默认 30001): " RES_PORT || RES_PORT=""
        RES_PORT=$(validate_port "${RES_PORT:-30001}" 30001)
        raw_rpass=$(prompt_required "  -> 家宽机 SS-2022 密钥 (32字节 Base64): ")
        RES_PASS=$(printf "%s" "$raw_rpass" | tr -d '[:space:]')
        PROXY_BLOCK="${PROXY_BLOCK}

  - name: \"${RES_NAME}\"
    type: ss
    server: $(yaml_quote "$RES_HOST")
    port: ${RES_PORT}
    cipher: 2022-blake3-aes-256-gcm
    password: $(yaml_quote "$RES_PASS")
    udp: true
    dialer-proxy: \"🚀 前置优化机\""
    fi

    local TUN_ENABLE="$def_tun"
    if [ "$def_tun" = "false" ]; then
        read -rp "  是否开启 TUN 全局网卡模式？（远程 SSH 服务器强烈选 n 防断网；本地软路由可选 y）[y/N]: " ASK_TUN
        [[ "${ASK_TUN:-n}" =~ ^[Yy]$ ]] && TUN_ENABLE="true" || TUN_ENABLE="false"
    else
        read -rp "  是否开启 TUN 虚拟网卡模式？（桌面端推荐选 Y；仅用系统代理可选 n）[Y/n]: " ASK_TUN
        [[ "${ASK_TUN:-y}" =~ ^[Nn]$ ]] && TUN_ENABLE="false" || TUN_ENABLE="true"
    fi

    read -rp "  是否拦截 UDP 443 (QUIC) 以保护驻地家宽光猫？[y/N]: " BLOCK_Q
    BLOCK_Q="${BLOCK_Q:-n}"
    local QUIC_RULE="  # - AND,((NETWORK,UDP),(DST-PORT,443)),REJECT"
    if [[ "$BLOCK_Q" =~ ^[Yy]$ ]]; then
        QUIC_RULE="  - AND,((NETWORK,UDP),(DST-PORT,443)),REJECT"
    fi

    local LANDING_PROXIES="      - 🚀 前置优化机"
    if [ -n "$RES_NAME" ]; then
        LANDING_PROXIES="      - ${RES_NAME}
      - 🚀 前置优化机"
    fi

    mkdir -p "$(dirname "$out_file")"
    (
    umask 077
    cat << EOF > "$out_file"
# Generated by CatEacc/vps-clash-runbook (Mihomo ${MIHOMO_VERSION}+)
mixed-port: 7890
allow-lan: false
bind-address: 127.0.0.1
mode: rule
log-level: warning
ipv6: false
unified-delay: true
tcp-concurrent: true
find-process-mode: strict

profile:
  store-selected: true
  store-fake-ip: true

sniffer:
  enable: true
  force-dns-mapping: true
  parse-pure-ip: true
  override-destination: false
  sniff:
    HTTP:
      ports: [80, 8080-8880]
      override-destination: true
    TLS:
      ports: [443, 8443]
    QUIC:
      ports: [443, 8443]

tun:
  enable: ${TUN_ENABLE}
  stack: mixed
  dns-hijack:
    - any:53
    - tcp://any:53
  auto-route: true
  auto-redirect: true
  auto-detect-interface: true
  strict-route: true

dns:
  enable: true
  listen: 127.0.0.1:1053
  ipv6: false
  respect-rules: true
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  fake-ip-filter:
    - "*.lan"
    - "*.local"
    - "*.arpa"
    - "+.msftconnecttest.com"
    - "+.msftncsi.com"
    - "connectivitycheck.gstatic.com"
    - "captive.apple.com"
    - "detectportal.firefox.com"
    - "localhost.ptlogin2.qq.com"
    - "localhost.sec.qq.com"
    - "time.*.com"
    - "time.*.gov"
    - "time.*.apple.com"
    - "ntp.*.com"
    - "+.pool.ntp.org"
    - "+.stun.*.*"
    - "+.stun.*.*.*"
    - "+.stun.*.*.*.*"
  default-nameserver:
    - 223.5.5.5
    - 119.29.29.29
  proxy-server-nameserver:
    - https://doh.pub/dns-query
    - https://dns.alidns.com/dns-query
  nameserver:
    - https://1.1.1.1/dns-query
    - https://8.8.8.8/dns-query
  nameserver-policy:
    "rule-set:cn_domain,private_domain":
      - https://doh.pub/dns-query
      - https://dns.alidns.com/dns-query

proxies:
${PROXY_BLOCK}

proxy-groups:
  - name: "🚀 前置优化机"
    type: select
    proxies:
      - ${RELAY_NAME}

  - name: "🏠 纯净家宽出口"
    type: select
    proxies:
${LANDING_PROXIES}

  - name: "🤖 AI 平台"
    type: select
    proxies:
      - 🏠 纯净家宽出口
      - 🚀 前置优化机

  - name: "🎬 海外流媒体"
    type: select
    proxies:
      - 🏠 纯净家宽出口
      - 🚀 前置优化机

  - name: "🌐 默认代理"
    type: select
    proxies:
      - 🚀 前置优化机
      - 🏠 纯净家宽出口
      - DIRECT

  - name: "🐟 漏网之鱼"
    type: select
    proxies:
      - 🌐 默认代理
      - DIRECT

rule-anchor:
  domain: &domain { type: http, interval: 86400, behavior: domain, format: mrs, proxy: "🚀 前置优化机" }
  ip: &ip { type: http, interval: 86400, behavior: ipcidr, format: mrs, proxy: "🚀 前置优化机" }

rule-providers:
  private_domain: { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/private.mrs" }
  private_ip:     { <<: *ip,     url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geoip/private.mrs" }
  cn_domain:      { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/cn.mrs" }
  cn_ip:          { <<: *ip,     url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geoip/cn.mrs" }
  openai:         { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/openai.mrs" }
  anthropic:      { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/anthropic.mrs" }
  gemini:         { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/google-gemini.mrs" }
  netflix:        { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/netflix.mrs" }
  tiktok:         { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/tiktok.mrs" }
  youtube:        { <<: *domain, url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geosite/youtube.mrs" }
  telegram_ip:    { <<: *ip,     url: "https://raw.githubusercontent.com/MetaCubeX/meta-rules-dat/meta/geo/geoip/telegram.mrs" }

rules:
${QUIC_RULE}
  - RULE-SET,private_domain,DIRECT
  - RULE-SET,private_ip,DIRECT,no-resolve
  - RULE-SET,openai,🤖 AI 平台
  - RULE-SET,anthropic,🤖 AI 平台
  - RULE-SET,gemini,🤖 AI 平台
  - DOMAIN-SUFFIX,challenges.cloudflare.com,🤖 AI 平台
  - DOMAIN-SUFFIX,hcaptcha.com,🤖 AI 平台
  - DOMAIN-SUFFIX,arkoselabs.com,🤖 AI 平台
  - DOMAIN-SUFFIX,recaptcha.net,🤖 AI 平台
  - DOMAIN-SUFFIX,stripe.com,🤖 AI 平台
  - DOMAIN-SUFFIX,stripe.network,🤖 AI 平台
  - DOMAIN-SUFFIX,withpersona.com,🤖 AI 平台
  - DOMAIN-SUFFIX,fpcdn.io,🤖 AI 平台
  - DOMAIN-SUFFIX,fptls.com,🤖 AI 平台
  - DOMAIN-SUFFIX,fpjs.io,🤖 AI 平台
  - RULE-SET,netflix,🎬 海外流媒体
  - RULE-SET,tiktok,🎬 海外流媒体
  - RULE-SET,youtube,🌐 默认代理
  - RULE-SET,telegram_ip,🌐 默认代理,no-resolve
  - RULE-SET,cn_domain,DIRECT
  - RULE-SET,cn_ip,DIRECT,no-resolve
  - MATCH,🐟 漏网之鱼
EOF
    )
    chmod 600 "$out_file"
}

case "$MODE" in
    1)
        OUT_FILE="./mihomo-config.yaml"
        generate_config "$OUT_FILE" "true"
        echo ""
        printf "  ${GREEN}配置已生成：${WHITE}${OUT_FILE}${R}\n"
        printf "  ${DIM}直接将该文件下载或复制导入 FlClash / Mihomo Party 即可使用。${R}\n"
        ;;
    2)
        if [ "$(id -u)" != "0" ]; then
            echo "[错误] 安装 Linux Mihomo 服务需要 root 权限！请先执行 sudo -i"
            exit 1
        fi
        if ! command -v systemctl >/dev/null 2>&1; then
            echo "[错误] 当前系统未使用 systemd（如 OpenWrt 请使用 OpenClash / Nikki 导入功能 1 生成的配置文件）"
            exit 1
        fi
        case "$ARCH_INFO" in
            x86_64|amd64)
                if grep -qw avx2 /proc/cpuinfo 2>/dev/null; then
                    M_ARCH="amd64"
                else
                    M_ARCH="amd64-compatible"
                    echo "  [提示] 检测到当前 x86_64 CPU 不支持 AVX2，自动选用 ${M_ARCH} 兼容内核防 SIGILL 崩溃"
                fi
                ;;
            aarch64|arm64) M_ARCH="arm64" ;;
            *)             echo "[错误] 暂不支持架构: ${ARCH_INFO}"; exit 1 ;;
        esac

        if ! command -v gzip >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
            if command -v apt-get >/dev/null 2>&1; then
                export DEBIAN_FRONTEND=noninteractive
                apt-get update -qq && apt-get install -y -qq curl gzip ca-certificates
            else
                echo "[错误] 缺少 curl 或 gzip，请先通过系统包管理器安装后再试。"
                exit 1
            fi
        fi

        echo "[1/3] 下载官方 Mihomo ${MIHOMO_VERSION} (${M_ARCH})..."
        mkdir -p /etc/mihomo /tmp/mihomo-dl
        chmod 700 /etc/mihomo
        curl -fsSL -o /tmp/mihomo-dl/mihomo.gz "https://github.com/MetaCubeX/mihomo/releases/download/${MIHOMO_VERSION}/mihomo-linux-${M_ARCH}-${MIHOMO_VERSION}.gz"
        gzip -dc /tmp/mihomo-dl/mihomo.gz > /usr/local/bin/mihomo.new
        chmod 755 /usr/local/bin/mihomo.new
        mv -f /usr/local/bin/mihomo.new /usr/local/bin/mihomo
        rm -rf /tmp/mihomo-dl

        echo "[2/3] 配置 /etc/mihomo/config.yaml..."
        IS_PLACEHOLDER="0"
        if [ ! -f /etc/mihomo/config.yaml ] || grep -q "REPLACE_WITH_YOUR_HY2_PASSWORD" /etc/mihomo/config.yaml 2>/dev/null; then
            read -rp "  是否立即交互生成 /etc/mihomo/config.yaml？[Y/n]: " GEN_NOW || GEN_NOW="n"
            GEN_NOW="${GEN_NOW:-y}"
            if [[ "$GEN_NOW" =~ ^[Yy]$ ]]; then
                generate_config /etc/mihomo/config.yaml.new "false"
                /usr/local/bin/mihomo -d /etc/mihomo -t -f /etc/mihomo/config.yaml.new
                mv -f /etc/mihomo/config.yaml.new /etc/mihomo/config.yaml
            else
                if [ ! -f /etc/mihomo/config.yaml ]; then
                    (umask 077; curl -fsSL -o /etc/mihomo/config.yaml "https://raw.githubusercontent.com/CatEacc/vps-clash-runbook/main/config.yaml")
                fi
                sed -i '/^tun:/,/^[^[:space:]]/ s/enable: true/enable: false/' /etc/mihomo/config.yaml 2>/dev/null || true
                IS_PLACEHOLDER="1"
            fi
        else
            read -rp "  检测到已有 /etc/mihomo/config.yaml，是否重新交互生成并覆盖？[y/N]: " REGEN_CFG || REGEN_CFG="n"
            if [[ "${REGEN_CFG:-n}" =~ ^[Yy]$ ]]; then
                generate_config /etc/mihomo/config.yaml.new "false"
                /usr/local/bin/mihomo -d /etc/mihomo -t -f /etc/mihomo/config.yaml.new
                mv -f /etc/mihomo/config.yaml.new /etc/mihomo/config.yaml
            fi
        fi
        chmod 600 /etc/mihomo/config.yaml

        echo "[3/3] 校验配置并注册 systemd 服务..."
        cat << 'EOF' > /etc/systemd/system/mihomo.service
[Unit]
Description=Mihomo (Clash Meta) Daemon
After=network-online.target
Wants=network-online.target
StartLimitIntervalSec=0

[Service]
Type=simple
ExecStart=/usr/local/bin/mihomo -d /etc/mihomo -f /etc/mihomo/config.yaml
Restart=always
RestartSec=3s
LimitNOFILE=1048576

[Install]
WantedBy=multi-user.target
EOF
        systemctl daemon-reload
        if [ "$IS_PLACEHOLDER" = "1" ]; then
            printf "  ${YELLOW}[提示] 当前 /etc/mihomo/config.yaml 为示例占位模板（已自动关闭 TUN 防断联，暂未开机自启）。${R}\n"
            printf "  ${DIM}请填入真实节点参数后执行：mihomo -d /etc/mihomo -t -f /etc/mihomo/config.yaml && systemctl enable --now mihomo${R}\n"
        else
            /usr/local/bin/mihomo -d /etc/mihomo -t -f /etc/mihomo/config.yaml
            systemctl enable mihomo >/dev/null 2>&1 || true
            systemctl restart mihomo
            printf "  ${GREEN}Mihomo 服务状态：$(systemctl is-active mihomo)${R}\n"
            printf "  ${DIM}混合代理监听: 127.0.0.1:7890 | 配置文件: /etc/mihomo/config.yaml${R}\n"
        fi
        ;;
    *)
        echo "[错误] 无效编号: ${MODE}，仅支持 1 或 2"
        exit 1
        ;;
esac

printf "\n  ${GREEN}──────────────────────────────────────────────────────────${R}\n"
printf "  ${CYAN}本脚本由 猫e/acc (CatEacc) 维护提供${R}\n"
printf "  ${SKY}GitHub:${R}  ${CYAN}https://github.com/CatEacc/vps-clash-runbook${R}\n"
printf "  ${SKY}Channel:${R} ${CYAN}https://t.me/CatCryptoMaster${R}\n"
printf "  ${GREEN}──────────────────────────────────────────────────────────${R}\n"
