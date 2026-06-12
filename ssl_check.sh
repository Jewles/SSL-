#!/bin/bash
# SSL 证书到期检查
# 用法: ./ssl_check.sh          # 循环交互模式，查完问是否继续
#       ./ssl_check.sh IP DOMAIN  # 单次查

set -euo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

check_one() {
    local ip="$1"
    local domain="$2"

    local cert_info
    cert_info=$(echo | openssl s_client -servername "$domain" -connect "${ip}:443" -showcerts 2>/dev/null | openssl x509 -noout -dates -subject -issuer 2>/dev/null) || {
        echo -e "${RED}[失败]${NC} $domain ($ip) — 连接失败或证书不可用"
        return 1
    }

    local not_before not_after
    not_before=$(echo "$cert_info" | grep 'notBefore=' | cut -d= -f2)
    not_after=$(echo "$cert_info" | grep 'notAfter=' | cut -d= -f2)
    local subject issuer
    subject=$(echo "$cert_info" | grep 'subject=' | cut -d= -f2-)
    issuer=$(echo "$cert_info" | grep 'issuer=' | cut -d= -f2-)

    local expire_epoch now_epoch
    expire_epoch=$(date -j -f "%b %d %T %Y %Z" "$not_after" +%s 2>/dev/null) || {
        echo -e "${RED}[失败]${NC} $domain ($ip) — 日期解析失败"
        return 1
    }
    now_epoch=$(date +%s)
    local remaining_days=$(( (expire_epoch - now_epoch) / 86400 ))

    echo -e "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e " 域名：   ${YELLOW}$domain${NC}"
    echo -e " IP：     $ip"
    echo -e " 主题：   $subject"
    echo -e " 签发者： $issuer"
    echo -e " 开始：   $not_before"
    echo -e " 到期：   $not_after"

    if [ "$remaining_days" -le 0 ]; then
        echo -e " 状态：   ${RED}❌ 已过期 ${remaining_days} 天${NC}"
    elif [ "$remaining_days" -le 7 ]; then
        echo -e " 状态：   ${RED}⚠️  仅剩 ${remaining_days} 天${NC}"
    elif [ "$remaining_days" -le 30 ]; then
        echo -e " 状态：   ${YELLOW}⚠️  剩余 ${remaining_days} 天${NC}"
    else
        echo -e " 状态：   ${GREEN}✅ 剩余 ${remaining_days} 天${NC}"
    fi
    echo -e "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
}

# ── 命令行参数模式：单次查 ──
if [ $# -ge 2 ]; then
    check_one "$1" "$2"
    exit 0
fi

# ── 循环交互模式 ──
while true; do
    read -p "IP 地址: " ip
    read -p "域名 (SNI): " domain
    check_one "$ip" "$domain"

    read -p "是否继续查询下一个？(y/回车继续, n退出): " yn
    case "$yn" in
        [nN]) echo "退出"; exit 0 ;;
        *) continue ;;
    esac
done