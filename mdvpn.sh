#!/bin/bash
# ============================================================================
# MasterDnsVPN - Advanced DNS Tunnel Manager
# Interactive Terminal Management Tool
# ============================================================================

set -euo pipefail

# --- Version ---
MDVPN_VERSION="2.0.0"

# --- Paths ---
INSTALL_DIR="/opt/mdvpn"
CONFIG_FILE="$INSTALL_DIR/server_config.toml"
ENCRYPT_KEY_FILE="$INSTALL_DIR/encrypt_key.txt"
SERVICE_NAME="masterdnsvpn"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
SHORTCUT_PATH="/usr/local/bin/mdvpn"
LOG_FILE="/var/log/mdvpn.log"
DNS_CACHE_FILE="$INSTALL_DIR/.dns_results_cache"
STATS_FILE="$INSTALL_DIR/.tunnel_stats"
SCRIPT_URL="https://raw.githubusercontent.com/masterking32/MasterDnsVPN/main/mdvpn.sh"

# --- Rainbow Colors (ANSI 256-color) ---
C_BLUE='\033[38;5;33m'
C_CYAN='\033[38;5;44m'
C_GREEN='\033[38;5;46m'
C_LIME='\033[38;5;118m'
C_YELLOW='\033[38;5;226m'
C_ORANGE='\033[38;5;208m'
C_RED='\033[38;5;196m'
C_PINK='\033[38;5;205m'
C_MAGENTA='\033[38;5;165m'
C_PURPLE='\033[38;5;129m'
C_WHITE='\033[38;5;255m'
C_GRAY='\033[38;5;245m'
C_DARK='\033[38;5;240m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'
BG_GREEN='\033[42m'
BG_RED='\033[41m'
BG_YELLOW='\033[43m'
BG_BLUE='\033[44m'

# Rainbow color array for menu lines
RAINBOW=(
    '\033[38;5;196m'  # Red
    '\033[38;5;208m'  # Orange
    '\033[38;5;226m'  # Yellow
    '\033[38;5;46m'   # Green
    '\033[38;5;44m'   # Cyan
    '\033[38;5;33m'   # Blue
    '\033[38;5;129m'  # Purple
    '\033[38;5;165m'  # Magenta
    '\033[38;5;205m'  # Pink
)

# --- Iranian DNS Resolvers (sorted by speed, fastest first) ---
IRAN_DNS_LIST=(
    "185.137.27.42"    "185.126.4.33"     "185.126.10.9"     "185.126.11.241"
    "185.126.5.49"     "185.137.25.214"   "185.164.72.97"    "188.0.240.2"
    "185.143.235.253"  "176.65.240.83"    "185.53.140.6"     "188.0.240.4"
    "178.239.151.228"  "185.137.25.208"   "185.137.25.215"   "185.137.25.74"
    "185.137.27.47"    "185.147.163.206"  "194.225.152.10"   "185.137.25.223"
    "185.89.112.26"    "109.230.204.64"   "109.230.204.66"   "185.126.10.33"
    "185.137.25.216"   "5.202.100.101"    "185.112.150.24"   "185.147.161.195"
    "185.191.79.210"   "31.47.37.92"      "185.126.5.41"     "185.137.27.46"
    "185.18.213.184"   "185.191.76.142"   "185.161.112.34"   "188.158.158.158"
    "185.126.16.27"    "185.147.161.200"  "185.191.79.211"   "185.49.86.202"
    "185.51.200.1"     "176.65.240.85"    "178.22.122.101"   "188.213.66.139"
    "185.112.150.26"   "185.142.95.10"    "188.0.240.6"      "109.230.223.170"
    "185.137.25.72"    "185.137.27.43"    "185.141.132.69"   "185.83.182.218"
    "188.121.146.226"  "185.161.112.33"   "185.137.27.45"    "185.4.29.181"
    "185.137.27.40"    "185.172.213.4"    "188.121.158.211"  "109.230.80.242"
    "176.65.240.91"    "185.126.203.103"  "185.235.196.6"    "185.8.174.140"
    "185.82.165.10"    "185.83.182.107"   "188.213.66.140"   "185.137.25.79"
    "185.165.119.49"   "185.8.175.187"    "5.202.100.100"    "176.65.241.236"
    "185.126.202.235"  "185.172.213.123"  "194.60.210.66"    "176.122.210.2"
    "176.65.240.92"    "185.126.1.166"    "185.126.5.40"     "109.230.95.196"
    "185.191.79.208"   "188.136.174.131"  "188.136.208.6"    "178.22.126.2"
    "185.112.36.223"   "188.136.174.133"  "213.176.123.5"    "176.65.240.84"
    "176.65.240.93"    "185.126.14.243"   "185.172.3.162"    "185.179.168.24"
    "185.254.165.5"    "194.59.215.36"    "185.192.113.26"   "109.230.80.218"
    "176.65.240.94"    "178.252.134.106"  "178.215.8.18"     "188.136.174.134"
    "109.230.94.130"   "176.65.240.82"    "194.59.215.37"    "109.230.88.22"
    "178.215.8.54"     "178.252.147.150"  "185.129.168.241"  "185.8.175.145"
    "188.136.174.118"  "194.225.115.9"    "185.82.165.66"    "194.225.144.2"
    "176.65.240.86"    "185.224.179.90"   "188.208.150.68"   "178.216.248.235"
    "185.172.0.218"    "185.53.141.54"    "188.121.145.94"   "188.208.151.64"
    "31.24.234.37"     "109.230.92.174"   "185.128.82.90"    "188.136.208.254"
    "109.230.93.138"   "188.136.208.251"  "194.225.115.10"   "194.59.214.30"
    "178.252.147.146"  "194.33.107.107"   "188.121.147.166"  "194.33.107.108"
    "185.181.180.138"  "185.53.141.35"    "194.48.198.108"   "109.230.80.219"
    "109.230.89.156"   "188.136.174.214"  "109.230.89.155"   "185.83.196.13"
    "109.230.92.182"   "178.252.147.148"  "185.172.0.238"    "109.162.128.193"
    "109.230.80.220"   "109.230.80.222"   "185.112.39.160"   "185.153.208.77"
    "185.224.179.204"  "178.216.248.236"  "185.142.158.162"  "188.121.100.200"
    "185.103.87.182"   "185.112.38.64"    "185.155.14.130"   "188.213.66.90"
    "185.140.4.79"     "188.121.148.186"  "188.136.208.249"  "188.136.174.34"
    "185.140.4.66"     "185.208.181.252"  "176.122.210.6"    "185.112.39.151"
    "185.140.4.67"     "188.136.174.86"   "194.60.209.26"    "188.121.157.186"
    "176.65.253.200"   "185.208.181.254"  "109.230.89.157"   "109.230.90.238"
    "185.215.154.23"   "109.230.94.246"   "188.121.129.228"  "188.121.157.234"
    "188.121.129.238"  "188.75.95.22"     "176.102.253.1"    "185.155.15.27"
    "188.136.208.242"  "188.121.129.227"  "188.121.145.182"  "178.216.248.237"
    "185.116.20.97"    "185.140.4.77"     "185.140.4.78"     "185.224.177.33"
    "185.208.181.253"  "109.230.81.54"    "185.89.112.20"    "178.252.132.222"
    "178.252.181.52"   "185.140.4.65"     "188.121.129.226"  "188.121.148.190"
    "194.225.92.17"    "194.225.101.32"
)

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

rainbow_line() {
    local text="$1"
    local idx="${2:-0}"
    local color_idx=$((idx % ${#RAINBOW[@]}))
    echo -e "${RAINBOW[$color_idx]}${BOLD}  $text${NC}"
}

print_separator() {
    local colors=("${RAINBOW[@]}")
    local line=""
    for i in $(seq 0 59); do
        local ci=$((i % ${#colors[@]}))
        line+="${colors[$ci]}━"
    done
    echo -e "${line}${NC}"
}

print_header() {
    clear
    echo ""
    echo -e "${C_RED}${BOLD}  ███╗   ███╗ █████╗ ███████╗████████╗███████╗██████╗ ${NC}"
    echo -e "${C_ORANGE}${BOLD}  ████╗ ████║██╔══██╗██╔════╝╚══██╔══╝██╔════╝██╔══██╗${NC}"
    echo -e "${C_YELLOW}${BOLD}  ██╔████╔██║███████║███████╗   ██║   █████╗  ██████╔╝${NC}"
    echo -e "${C_GREEN}${BOLD}  ██║╚██╔╝██║██╔══██║╚════██║   ██║   ██╔══╝  ██╔══██╗${NC}"
    echo -e "${C_CYAN}${BOLD}  ██║ ╚═╝ ██║██║  ██║███████║   ██║   ███████╗██║  ██║${NC}"
    echo -e "${C_BLUE}${BOLD}  ╚═╝     ╚═╝╚═╝  ╚═╝╚══════╝   ╚═╝   ╚══════╝╚═╝  ╚═╝${NC}"
    echo ""
    echo -e "${C_PURPLE}${BOLD}  ██████╗ ███╗   ██╗███████╗    ██╗   ██╗██████╗ ███╗   ██╗${NC}"
    echo -e "${C_MAGENTA}${BOLD}  ██╔══██╗████╗  ██║██╔════╝    ██║   ██║██╔══██╗████╗  ██║${NC}"
    echo -e "${C_PINK}${BOLD}  ██║  ██║██╔██╗ ██║███████╗    ██║   ██║██████╔╝██╔██╗ ██║${NC}"
    echo -e "${C_RED}${BOLD}  ██║  ██║██║╚██╗██║╚════██║    ╚██╗ ██╔╝██╔═══╝ ██║╚██╗██║${NC}"
    echo -e "${C_ORANGE}${BOLD}  ██████╔╝██║ ╚████║███████║     ╚████╔╝ ██║     ██║ ╚████║${NC}"
    echo -e "${C_YELLOW}${BOLD}  ╚═════╝ ╚═╝  ╚═══╝╚══════╝      ╚═══╝  ╚═╝     ╚═╝  ╚═══╝${NC}"
    echo ""
    print_separator
    echo -e "${C_GRAY}  DNS Tunnel Manager v${MDVPN_VERSION}           github.com/masterking32${NC}"
    print_separator
    echo ""
}

msg_ok() { echo -e "  ${C_GREEN}${BOLD}[✓]${NC} ${C_WHITE}$1${NC}"; }
msg_err() { echo -e "  ${C_RED}${BOLD}[✗]${NC} ${C_WHITE}$1${NC}"; }
msg_warn() { echo -e "  ${C_YELLOW}${BOLD}[!]${NC} ${C_WHITE}$1${NC}"; }
msg_info() { echo -e "  ${C_CYAN}${BOLD}[i]${NC} ${C_WHITE}$1${NC}"; }
msg_ask() { echo -ne "  ${C_BLUE}${BOLD}[?]${NC} ${C_WHITE}$1${NC} "; }

msg_fatal() {
    echo -e "  ${C_RED}${BOLD}[✗] $1${NC}"
    exit 1
}

press_enter() {
    echo ""
    echo -ne "  ${C_GRAY}Press Enter to continue...${NC}"
    read -r </dev/tty
}

ask_input() {
    local prompt="$1"
    local default="$2"
    local var_name="$3"
    if [[ -n "$default" ]]; then
        msg_ask "${prompt} [${C_CYAN}${default}${NC}${C_WHITE}]: "
    else
        msg_ask "${prompt}: "
    fi
    read -r input </dev/tty
    if [[ -z "$input" ]]; then
        eval "$var_name='$default'"
    else
        eval "$var_name='$input'"
    fi
}

ask_yes_no() {
    local prompt="$1"
    local default="${2:-y}"
    local hint="Y/n"
    [[ "$default" == "n" ]] && hint="y/N"
    msg_ask "${prompt} [${hint}]: "
    read -r answer </dev/tty
    answer="${answer:-$default}"
    [[ "${answer,,}" == "y" ]]
}

check_root() {
    if [[ "$EUID" -ne 0 ]]; then
        msg_fatal "This script must be run as root (sudo)."
    fi
}

is_installed() {
    [[ -f "$SERVICE_FILE" ]] && [[ -d "$INSTALL_DIR" ]]
}

is_running() {
    systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null
}

get_config_value() {
    local key="$1"
    if [[ -f "$CONFIG_FILE" ]]; then
        grep "^${key}" "$CONFIG_FILE" 2>/dev/null | head -1 | sed 's/.*=\s*//' | tr -d '"' | tr -d "'" | tr -d ' ' | tr -d '[]'
    fi
}

set_config_value() {
    local key="$1"
    local value="$2"
    if [[ -f "$CONFIG_FILE" ]]; then
        if grep -q "^${key}" "$CONFIG_FILE"; then
            sed -i "s|^${key}.*|${key} = ${value}|" "$CONFIG_FILE"
        else
            echo "${key} = ${value}" >> "$CONFIG_FILE"
        fi
    fi
}

# ============================================================================
# TUNNEL STATUS & MONITORING
# ============================================================================

get_tunnel_status() {
    # Returns: active / inactive / slow
    if ! is_running; then
        echo "inactive"
        return
    fi

    # Check if port 53 is actually listening
    if ! ss -ulnp 2>/dev/null | grep -q ':53 '; then
        echo "inactive"
        return
    fi

    # Check recent logs for errors (last 30 seconds)
    local errors
    errors=$(journalctl -u "$SERVICE_NAME" --since "30 seconds ago" --no-pager 2>/dev/null | grep -ci "error\|timeout\|fail" || true)

    if [[ "$errors" -gt 5 ]]; then
        echo "slow"
    else
        echo "active"
    fi
}

show_status_badge() {
    local status
    status=$(get_tunnel_status)
    case "$status" in
        active)
            echo -e "  ${BG_GREEN}${BOLD}${C_WHITE}  TUNNEL ACTIVE  ${NC}  ${C_GREEN}Port 53 Listening${NC}"
            ;;
        slow)
            echo -e "  ${BG_YELLOW}${BOLD}${C_WHITE}  TUNNEL SLOW    ${NC}  ${C_YELLOW}High Error Rate${NC}"
            ;;
        inactive)
            echo -e "  ${BG_RED}${BOLD}${C_WHITE}  TUNNEL DOWN    ${NC}  ${C_RED}Service Stopped${NC}"
            ;;
    esac
}

show_traffic_stats() {
    if ! is_running; then
        return
    fi

    # Get network stats from /proc for port 53
    local rx_bytes tx_bytes
    local iface
    iface=$(ip route | grep default | awk '{print $5}' | head -1)

    if [[ -n "$iface" ]]; then
        rx_bytes=$(cat /sys/class/net/"$iface"/statistics/rx_bytes 2>/dev/null || echo 0)
        tx_bytes=$(cat /sys/class/net/"$iface"/statistics/tx_bytes 2>/dev/null || echo 0)

        # Format bytes to human-readable
        local rx_hr tx_hr
        rx_hr=$(numfmt --to=iec-i --suffix=B "$rx_bytes" 2>/dev/null || echo "${rx_bytes}B")
        tx_hr=$(numfmt --to=iec-i --suffix=B "$tx_bytes" 2>/dev/null || echo "${tx_bytes}B")

        echo -e "  ${C_CYAN}Download:${NC} ${C_WHITE}${rx_hr}${NC}    ${C_ORANGE}Upload:${NC} ${C_WHITE}${tx_hr}${NC}"
    fi
}

# ============================================================================
# DNS RESOLVER TESTING
# ============================================================================

test_single_dns() {
    local dns_ip="$1"
    local domain="$2"
    local timeout="${3:-2}"

    # Test DNS resolution time
    local start end elapsed
    start=$(date +%s%N)

    if timeout "$timeout" dig @"$dns_ip" "$domain" A +short +time=1 +tries=1 >/dev/null 2>&1; then
        end=$(date +%s%N)
        elapsed=$(( (end - start) / 1000000 )) # milliseconds
        echo "$elapsed $dns_ip"
    fi
}

test_dns_resolvers() {
    local domain="$1"
    local max_workers="${2:-20}"
    local max_dns="${3:-10}"
    local test_timeout="${4:-3}"

    echo ""
    msg_info "Testing ${#IRAN_DNS_LIST[@]} Iranian DNS resolvers..."
    msg_info "Workers: ${max_workers} | Timeout: ${test_timeout}s"
    echo ""

    local results_file
    results_file=$(mktemp)
    local pids=()
    local active=0
    local tested=0
    local total=${#IRAN_DNS_LIST[@]}

    for dns_ip in "${IRAN_DNS_LIST[@]}"; do
        while [[ $active -ge $max_workers ]]; do
            # Wait for any child to finish
            wait -n 2>/dev/null || true
            active=$(jobs -rp | wc -l)
        done

        (
            result=$(test_single_dns "$dns_ip" "$domain" "$test_timeout")
            if [[ -n "$result" ]]; then
                echo "$result" >> "$results_file"
            fi
        ) &
        pids+=($!)
        active=$(jobs -rp | wc -l)
        tested=$((tested + 1))

        # Progress bar
        local pct=$((tested * 100 / total))
        local filled=$((pct / 2))
        local empty=$((50 - filled))
        printf "\r  ${C_CYAN}[${NC}"
        printf "%0.s█" $(seq 1 $filled 2>/dev/null) 2>/dev/null || true
        printf "%0.s░" $(seq 1 $empty 2>/dev/null) 2>/dev/null || true
        printf "${C_CYAN}]${NC} ${C_WHITE}%3d%%${NC} (%d/%d)" "$pct" "$tested" "$total"
    done

    # Wait for all remaining jobs
    wait 2>/dev/null || true
    echo ""
    echo ""

    # Sort results by latency and pick the best ones
    if [[ -s "$results_file" ]]; then
        local count
        count=$(wc -l < "$results_file")
        msg_ok "Found ${C_GREEN}${count}${NC}${C_WHITE} responsive DNS resolvers"
        echo ""

        # Show top results
        echo -e "  ${C_CYAN}${BOLD}  Rank   Latency     IP Address${NC}"
        print_separator

        local rank=0
        while IFS=' ' read -r latency ip; do
            rank=$((rank + 1))
            if [[ $rank -le $max_dns ]]; then
                local color
                if [[ $latency -lt 50 ]]; then
                    color="$C_GREEN"
                elif [[ $latency -lt 150 ]]; then
                    color="$C_YELLOW"
                else
                    color="$C_ORANGE"
                fi
                printf "  ${RAINBOW[$((rank % ${#RAINBOW[@]}))]}  #%-4d${NC}  ${color}%4dms${NC}      ${C_WHITE}%s${NC}\n" "$rank" "$latency" "$ip"
            fi
            [[ $rank -ge $max_dns ]] && break
        done < <(sort -n "$results_file")

        echo ""

        # Save selected DNS list
        local selected_dns=()
        while IFS=' ' read -r _ ip; do
            selected_dns+=("$ip")
            [[ ${#selected_dns[@]} -ge $max_dns ]] && break
        done < <(sort -n "$results_file")

        rm -f "$results_file"

        # Return selected DNS as comma-separated
        local dns_str=""
        for d in "${selected_dns[@]}"; do
            [[ -n "$dns_str" ]] && dns_str+=","
            dns_str+="$d"
        done
        echo "$dns_str" > "$DNS_CACHE_FILE"
        return 0
    else
        rm -f "$results_file"
        msg_err "No responsive DNS resolvers found!"
        return 1
    fi
}

# ============================================================================
# INSTALLATION
# ============================================================================

do_install() {
    print_header

    if is_installed; then
        msg_warn "MasterDnsVPN is already installed!"
        if ! ask_yes_no "Do you want to reinstall?"; then
            return
        fi
    fi

    echo -e "  ${C_CYAN}${BOLD}--- Installation Wizard ---${NC}"
    echo ""

    # ---- Question 1: Domain ----
    echo -e "  ${C_BLUE}${BOLD}Step 1/5${NC} ${C_WHITE}- Domain Configuration${NC}"
    echo -e "  ${C_GRAY}Enter the domain that has NS Record pointing to this server.${NC}"
    echo -e "  ${C_GRAY}Example: If your domain is example.com, and NS record is vpn.example.com${NC}"
    echo ""
    ask_input "NS Record Domain (e.g. vpn.example.com)" "" DOMAIN

    while [[ -z "$DOMAIN" ]]; do
        msg_err "Domain is required!"
        ask_input "NS Record Domain" "" DOMAIN
    done
    echo ""

    # ---- Question 2: Encryption ----
    echo -e "  ${C_ORANGE}${BOLD}Step 2/5${NC} ${C_WHITE}- Encryption Method${NC}"
    echo ""
    rainbow_line "1) XOR         - Fast, low overhead (Recommended)" 0
    rainbow_line "2) ChaCha20    - Balanced speed & security" 1
    rainbow_line "3) AES-128-GCM - Good security" 2
    rainbow_line "4) AES-192-GCM - Strong security" 3
    rainbow_line "5) AES-256-GCM - Maximum security (slower)" 4
    echo ""
    ask_input "Encryption method" "1" ENC_METHOD

    case "$ENC_METHOD" in
        1) ENC_NUM=1 ;;
        2) ENC_NUM=2 ;;
        3) ENC_NUM=3 ;;
        4) ENC_NUM=4 ;;
        5) ENC_NUM=5 ;;
        *) ENC_NUM=1 ;;
    esac
    echo ""

    # ---- Question 3: Protocol ----
    echo -e "  ${C_GREEN}${BOLD}Step 3/5${NC} ${C_WHITE}- Protocol Type${NC}"
    echo ""
    rainbow_line "1) SOCKS5 - Optimized, less bandwidth (Recommended)" 0
    rainbow_line "2) TCP    - For VLESS/VMess/Shadowsocks forwarding" 1
    echo ""
    ask_input "Protocol type" "1" PROTO_CHOICE

    case "$PROTO_CHOICE" in
        2) PROTO_TYPE="TCP" ;;
        *) PROTO_TYPE="SOCKS5" ;;
    esac

    # If TCP, ask for forward port
    FORWARD_IP="127.0.0.1"
    FORWARD_PORT="1080"
    USE_EXT_SOCKS="false"

    if [[ "$PROTO_TYPE" == "TCP" ]]; then
        echo ""
        echo -e "  ${C_GRAY}TCP mode: Traffic will be forwarded to a local service (e.g. Xray/V2ray).${NC}"
        ask_input "Forward IP" "127.0.0.1" FORWARD_IP
        ask_input "Forward Port (e.g. X-UI inbound port)" "1080" FORWARD_PORT
    elif [[ "$PROTO_TYPE" == "SOCKS5" ]]; then
        echo ""
        if ask_yes_no "Forward SOCKS5 to external proxy (e.g. Xray)?" "n"; then
            USE_EXT_SOCKS="true"
            ask_input "Forward IP" "127.0.0.1" FORWARD_IP
            ask_input "Forward Port" "1080" FORWARD_PORT
        fi
    fi
    echo ""

    # ---- Question 4: DNS Count ----
    echo -e "  ${C_PURPLE}${BOLD}Step 4/5${NC} ${C_WHITE}- DNS Resolver Settings${NC}"
    echo -e "  ${C_GRAY}How many of the fastest DNS resolvers should be used?${NC}"
    echo ""
    ask_input "Number of DNS resolvers to select" "10" DNS_COUNT
    DNS_COUNT="${DNS_COUNT//[!0-9]/}"
    [[ -z "$DNS_COUNT" || "$DNS_COUNT" -lt 1 ]] && DNS_COUNT=10
    [[ "$DNS_COUNT" -gt 50 ]] && DNS_COUNT=50
    echo ""

    # ---- Question 5: DNS Worker Count ----
    echo -e "  ${C_MAGENTA}${BOLD}Step 5/5${NC} ${C_WHITE}- Test Workers${NC}"
    echo -e "  ${C_GRAY}More workers = faster testing, but uses more resources.${NC}"
    echo ""
    ask_input "Number of parallel test workers" "30" DNS_WORKERS
    DNS_WORKERS="${DNS_WORKERS//[!0-9]/}"
    [[ -z "$DNS_WORKERS" || "$DNS_WORKERS" -lt 1 ]] && DNS_WORKERS=30
    [[ "$DNS_WORKERS" -gt 100 ]] && DNS_WORKERS=100
    echo ""

    # ---- Summary ----
    print_separator
    echo -e "  ${C_CYAN}${BOLD}Installation Summary:${NC}"
    echo ""
    rainbow_line "Domain:      $DOMAIN" 0
    rainbow_line "Encryption:  $ENC_NUM ($(case $ENC_NUM in 1) echo XOR;; 2) echo ChaCha20;; 3) echo AES-128;; 4) echo AES-192;; 5) echo AES-256;; esac))" 1
    rainbow_line "Protocol:    $PROTO_TYPE" 2
    rainbow_line "Forward:     $FORWARD_IP:$FORWARD_PORT" 3
    rainbow_line "DNS Count:   $DNS_COUNT" 4
    rainbow_line "Workers:     $DNS_WORKERS" 5
    echo ""
    print_separator

    if ! ask_yes_no "Start installation?"; then
        msg_warn "Installation cancelled."
        press_enter
        return
    fi

    echo ""
    msg_info "Starting installation..."
    echo ""

    # ---- Step 1: System prep ----
    msg_info "Updating system packages..."
    apt-get update -y > /dev/null 2>&1
    apt-get install -y lsof net-tools wget unzip curl ca-certificates dnsutils > /dev/null 2>&1
    msg_ok "System packages ready"

    # ---- Step 2: Port 53 ----
    msg_info "Preparing port 53..."

    if systemctl list-unit-files 2>/dev/null | grep -q "${SERVICE_NAME}.service"; then
        systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    fi

    if lsof -i :53 -t > /dev/null 2>&1; then
        msg_warn "Port 53 is in use, attempting to free it..."

        if systemctl is-active --quiet systemd-resolved; then
            sed -i 's/#DNSStubListener=yes/DNSStubListener=no/' /etc/systemd/resolved.conf
            sed -i 's/DNSStubListener=yes/DNSStubListener=no/' /etc/systemd/resolved.conf
            if ! grep -q "DNS=8.8.8.8" /etc/systemd/resolved.conf; then
                echo "DNS=8.8.8.8" >> /etc/systemd/resolved.conf
            fi
            systemctl restart systemd-resolved
        fi

        for srv in bind9 named dnsmasq; do
            if systemctl is-active --quiet "$srv" 2>/dev/null; then
                systemctl stop "$srv" && systemctl disable "$srv" > /dev/null 2>&1
                msg_info "Disabled $srv"
            fi
        done

        if lsof -i :53 -t > /dev/null 2>&1; then
            msg_fatal "Port 53 is still in use! Please free it manually."
        fi
    fi
    msg_ok "Port 53 is available"

    # ---- Step 3: Firewall ----
    msg_info "Configuring firewall..."
    if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -qw active; then
        ufw allow 53/udp >/dev/null 2>&1
        msg_ok "Port 53/udp opened (UFW)"
    elif command -v firewall-cmd >/dev/null 2>&1 && systemctl is-active --quiet firewalld; then
        firewall-cmd --permanent --add-port=53/udp >/dev/null 2>&1
        firewall-cmd --reload >/dev/null 2>&1
        msg_ok "Port 53/udp opened (Firewalld)"
    elif command -v iptables >/dev/null 2>&1; then
        if ! iptables -C INPUT -p udp --dport 53 -j ACCEPT 2>/dev/null; then
            iptables -I INPUT -p udp --dport 53 -j ACCEPT
            if command -v netfilter-persistent >/dev/null 2>&1; then
                netfilter-persistent save >/dev/null 2>&1
            fi
        fi
        msg_ok "Port 53/udp opened (iptables)"
    else
        msg_warn "No firewall detected, skipping"
    fi

    # ---- Step 4: Download ----
    msg_info "Downloading MasterDnsVPN server..."
    mkdir -p "$INSTALL_DIR"
    cd "$INSTALL_DIR"

    ARCH=$(uname -m)
    [[ -f /etc/os-release ]] && . /etc/os-release || true

    if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
        DL_URL="https://github.com/masterking32/MasterDnsVPN/releases/latest/download/MasterDnsVPN_Server_Linux_ARM64.zip"
        PREFIX="MasterDnsVPN_Server_Linux_ARM64"
    elif [[ "$ARCH" == "x86_64" ]]; then
        LEGACY=0
        [[ "${ID:-}" == "ubuntu" && ${VERSION_ID%%.*} -le 20 ]] && LEGACY=1
        [[ "${ID:-}" == "debian" && ${VERSION_ID%%.*} -le 11 ]] && LEGACY=1

        if [[ $LEGACY -eq 1 ]]; then
            DL_URL="https://github.com/masterking32/MasterDnsVPN/releases/latest/download/MasterDnsVPN_Server_Linux-Legacy_AMD64.zip"
            PREFIX="MasterDnsVPN_Server_Linux-Legacy_AMD64"
        else
            DL_URL="https://github.com/masterking32/MasterDnsVPN/releases/latest/download/MasterDnsVPN_Server_Linux_AMD64.zip"
            PREFIX="MasterDnsVPN_Server_Linux_AMD64"
        fi
    else
        msg_fatal "Unsupported architecture: $ARCH"
    fi

    [[ -f "$CONFIG_FILE" ]] && cp "$CONFIG_FILE" "${CONFIG_FILE}.bak"

    wget -qO "server.zip" "$DL_URL" || msg_fatal "Download failed! Check internet connection."
    unzip -q -o "server.zip" && rm -f "server.zip"
    msg_ok "Server binary downloaded"

    EXECUTABLE=$(ls -t ${PREFIX}_v* 2>/dev/null | head -n 1)
    [[ -z "$EXECUTABLE" ]] && msg_fatal "Server binary not found in the package!"
    chmod +x "$EXECUTABLE"

    # ---- Step 5: Configuration ----
    msg_info "Writing configuration..."

    # If backup exists, restore, otherwise use the downloaded default
    if [[ -f "${CONFIG_FILE}.bak" ]]; then
        local bak_ver cur_ver
        bak_ver=$(grep "^CONFIG_VERSION" "${CONFIG_FILE}.bak" 2>/dev/null | awk -F'=' '{print $2}' | tr -d ' "' || echo "0")
        cur_ver=$(grep "^CONFIG_VERSION" "$CONFIG_FILE" 2>/dev/null | awk -F'=' '{print $2}' | tr -d ' "' || echo "1.0")
        if [[ "$bak_ver" == "$cur_ver" ]]; then
            mv -f "${CONFIG_FILE}.bak" "$CONFIG_FILE"
        else
            rm -f "${CONFIG_FILE}.bak"
        fi
    fi

    # Apply user settings
    set_config_value "DOMAIN" "[\"${DOMAIN}\"]"
    set_config_value "DATA_ENCRYPTION_METHOD" "$ENC_NUM"
    set_config_value "PROTOCOL_TYPE" "\"${PROTO_TYPE}\""
    set_config_value "FORWARD_IP" "\"${FORWARD_IP}\""
    set_config_value "FORWARD_PORT" "$FORWARD_PORT"
    set_config_value "USE_EXTERNAL_SOCKS5" "$USE_EXT_SOCKS"

    # Sensible defaults
    set_config_value "UDP_HOST" "\"0.0.0.0\""
    set_config_value "UDP_PORT" "53"
    set_config_value "ARQ_INITIAL_RTO" "0.5"
    set_config_value "ARQ_MAX_RTO" "1.5"
    set_config_value "ARQ_WINDOW_SIZE" "3000"
    set_config_value "MAX_CONCURRENT_REQUESTS" "1000"
    set_config_value "MAX_PACKETS_PER_BATCH" "20"
    set_config_value "SOCKET_BUFFER_SIZE" "8388608"
    set_config_value "SESSION_TIMEOUT" "300"
    set_config_value "SESSION_CLEANUP_INTERVAL" "60"
    set_config_value "LOG_LEVEL" "\"INFO\""

    msg_ok "Configuration written"

    # ---- Step 6: Generate encryption key ----
    msg_info "Generating encryption key..."
    ./"$EXECUTABLE" > /tmp/mdvpn_init.log 2>&1 &
    local app_pid=$!
    local ready=false
    for _ in {1..10}; do
        if grep -q "Using encryption key" /tmp/mdvpn_init.log 2>/dev/null; then
            ready=true
            break
        fi
        sleep 1
    done
    kill "$app_pid" 2>/dev/null || true
    wait "$app_pid" 2>/dev/null || true
    rm -f /tmp/mdvpn_init.log

    if [[ "$ready" == false ]]; then
        msg_warn "Could not auto-detect key generation. Checking if key file exists..."
        if [[ ! -f "$ENCRYPT_KEY_FILE" ]]; then
            msg_fatal "Failed to generate encryption key. Is port 53 free?"
        fi
    fi

    local enc_key
    enc_key=$(cat "$ENCRYPT_KEY_FILE" 2>/dev/null || echo "UNKNOWN")
    msg_ok "Encryption key generated"

    # ---- Step 7: Systemd service ----
    msg_info "Installing systemd service..."
    cat > "$SERVICE_FILE" <<SVCEOF
[Unit]
Description=MasterDnsVPN DNS Tunnel Server
After=network.target

[Service]
Type=simple
WorkingDirectory=$INSTALL_DIR
ExecStart=$INSTALL_DIR/$EXECUTABLE
Restart=always
RestartSec=5
User=root
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
SVCEOF

    systemctl daemon-reload
    systemctl enable "$SERVICE_NAME" >/dev/null 2>&1
    systemctl start "$SERVICE_NAME"
    msg_ok "Service installed and started"

    # ---- Step 8: Install shortcut ----
    msg_info "Installing 'mdvpn' shortcut..."
    local script_path
    script_path=$(readlink -f "$0")
    cat > "$SHORTCUT_PATH" <<SCEOF
#!/bin/bash
exec bash "$script_path" "\$@"
SCEOF
    chmod +x "$SHORTCUT_PATH"
    msg_ok "Shortcut installed: type 'mdvpn' anywhere"

    # ---- Step 9: Test DNS resolvers ----
    echo ""
    msg_info "Now testing Iranian DNS resolvers to find the fastest ones..."
    test_dns_resolvers "$DOMAIN" "$DNS_WORKERS" "$DNS_COUNT" 3

    # ---- Step 10: Verify ----
    sleep 2
    if is_running; then
        echo ""
        print_separator
        echo ""
        msg_ok "${C_GREEN}${BOLD}Installation completed successfully!${NC}"
        echo ""
        show_status_badge
        echo ""
        print_separator
        echo ""
        echo -e "  ${C_CYAN}${BOLD}Encryption Key:${NC}"
        echo -e "  ${BG_BLUE}${BOLD}${C_WHITE}  ${enc_key}  ${NC}"
        echo ""
        print_separator
        echo ""
        echo -e "  ${C_YELLOW}${BOLD}Client Configuration:${NC}"
        echo ""
        rainbow_line "DOMAINS = [\"${DOMAIN}\"]" 0
        rainbow_line "DATA_ENCRYPTION_METHOD = ${ENC_NUM}" 1
        rainbow_line "ENCRYPTION_KEY = \"${enc_key}\"" 2
        rainbow_line "PROTOCOL_TYPE = \"${PROTO_TYPE}\"" 3
        echo ""

        # Show DNS resolvers for client config
        if [[ -f "$DNS_CACHE_FILE" ]]; then
            local dns_list
            dns_list=$(cat "$DNS_CACHE_FILE")
            echo -e "  ${C_PURPLE}${BOLD}Tested DNS Resolvers (for client):${NC}"
            echo -e "  ${C_GRAY}RESOLVER_DNS_SERVERS = [${NC}"
            IFS=',' read -ra DNS_ARR <<< "$dns_list"
            for i in "${!DNS_ARR[@]}"; do
                local comma=","
                [[ $i -eq $((${#DNS_ARR[@]} - 1)) ]] && comma=""
                rainbow_line "    \"${DNS_ARR[$i]}\"${comma}" "$i"
            done
            echo -e "  ${C_GRAY}]${NC}"
        fi
        echo ""

        # Show X-UI Outbound info
        print_separator
        echo ""
        echo -e "  ${C_ORANGE}${BOLD}X-UI Outbound Configuration (SOCKS5):${NC}"
        echo ""
        echo -e "  ${C_GRAY}Add this as an Outbound in X-UI panel:${NC}"
        echo ""
        echo -e "  ${C_WHITE}${BOLD}{${NC}"
        echo -e "  ${C_CYAN}  \"tag\"${NC}: ${C_GREEN}\"mdvpn-tunnel\"${NC},"
        echo -e "  ${C_CYAN}  \"protocol\"${NC}: ${C_GREEN}\"socks\"${NC},"
        echo -e "  ${C_CYAN}  \"settings\"${NC}: {"
        echo -e "  ${C_CYAN}    \"servers\"${NC}: [{"
        echo -e "  ${C_CYAN}      \"address\"${NC}: ${C_GREEN}\"127.0.0.1\"${NC},"
        echo -e "  ${C_CYAN}      \"port\"${NC}: ${C_YELLOW}1080${NC},"
        echo -e "  ${C_CYAN}      \"users\"${NC}: [{"
        echo -e "  ${C_CYAN}        \"user\"${NC}: ${C_GREEN}\"master_dns_vpn\"${NC},"
        echo -e "  ${C_CYAN}        \"pass\"${NC}: ${C_GREEN}\"master_dns_vpn\"${NC}"
        echo -e "  ${C_WHITE}      }]"
        echo -e "  ${C_WHITE}    }]"
        echo -e "  ${C_WHITE}  }"
        echo -e "  ${C_WHITE}${BOLD}}${NC}"
        echo ""
        echo -e "  ${C_GRAY}Note: Client listens on 127.0.0.1:1080 with SOCKS5 by default.${NC}"
        echo -e "  ${C_GRAY}Add this outbound in X-UI, then set a routing rule to use it.${NC}"
        echo ""
        print_separator
    else
        msg_err "Service failed to start. Check logs with: journalctl -u $SERVICE_NAME -f"
    fi

    press_enter
}

# ============================================================================
# SERVICE MANAGEMENT
# ============================================================================

do_start() {
    if ! is_installed; then
        msg_err "MasterDnsVPN is not installed. Install first."
        press_enter
        return
    fi
    systemctl start "$SERVICE_NAME"
    sleep 1
    if is_running; then
        msg_ok "Tunnel started successfully"
    else
        msg_err "Failed to start tunnel"
    fi
    press_enter
}

do_stop() {
    if ! is_installed; then
        msg_err "MasterDnsVPN is not installed."
        press_enter
        return
    fi
    systemctl stop "$SERVICE_NAME"
    msg_ok "Tunnel stopped"
    press_enter
}

do_restart() {
    if ! is_installed; then
        msg_err "MasterDnsVPN is not installed."
        press_enter
        return
    fi
    systemctl restart "$SERVICE_NAME"
    sleep 2
    if is_running; then
        msg_ok "Tunnel restarted successfully"
    else
        msg_err "Failed to restart tunnel"
    fi
    press_enter
}

# ============================================================================
# STATUS DASHBOARD
# ============================================================================

do_status() {
    print_header

    if ! is_installed; then
        msg_err "MasterDnsVPN is not installed."
        press_enter
        return
    fi

    echo -e "  ${C_CYAN}${BOLD}--- Tunnel Dashboard ---${NC}"
    echo ""

    # Status badge
    show_status_badge
    echo ""
    print_separator
    echo ""

    # Service info
    local svc_status
    svc_status=$(systemctl show "$SERVICE_NAME" --property=ActiveState --value 2>/dev/null || echo "unknown")
    local svc_uptime
    svc_uptime=$(systemctl show "$SERVICE_NAME" --property=ActiveEnterTimestamp --value 2>/dev/null || echo "unknown")
    local svc_pid
    svc_pid=$(systemctl show "$SERVICE_NAME" --property=MainPID --value 2>/dev/null || echo "0")
    local svc_mem=""
    if [[ "$svc_pid" != "0" && -n "$svc_pid" ]]; then
        svc_mem=$(ps -o rss= -p "$svc_pid" 2>/dev/null || echo "0")
        svc_mem=$(( ${svc_mem:-0} / 1024 ))
    fi

    echo -e "  ${C_BLUE}Service:${NC}     ${C_WHITE}${svc_status}${NC}"
    echo -e "  ${C_CYAN}Since:${NC}       ${C_WHITE}${svc_uptime}${NC}"
    [[ "$svc_pid" != "0" ]] && echo -e "  ${C_GREEN}PID:${NC}         ${C_WHITE}${svc_pid}${NC}"
    [[ -n "$svc_mem" && "$svc_mem" != "0" ]] && echo -e "  ${C_YELLOW}Memory:${NC}      ${C_WHITE}${svc_mem} MB${NC}"
    echo ""

    # Port check
    if ss -ulnp 2>/dev/null | grep -q ':53 '; then
        echo -e "  ${C_GREEN}Port 53:${NC}     ${C_GREEN}${BOLD}LISTENING${NC}"
    else
        echo -e "  ${C_RED}Port 53:${NC}     ${C_RED}${BOLD}NOT LISTENING${NC}"
    fi
    echo ""

    # Config info
    if [[ -f "$CONFIG_FILE" ]]; then
        local domain enc proto
        domain=$(get_config_value "DOMAIN")
        enc=$(get_config_value "DATA_ENCRYPTION_METHOD")
        proto=$(get_config_value "PROTOCOL_TYPE")

        print_separator
        echo ""
        echo -e "  ${C_PURPLE}${BOLD}Configuration:${NC}"
        echo -e "  ${C_BLUE}Domain:${NC}      ${C_WHITE}${domain}${NC}"
        echo -e "  ${C_CYAN}Encryption:${NC}  ${C_WHITE}${enc}${NC}"
        echo -e "  ${C_GREEN}Protocol:${NC}    ${C_WHITE}${proto}${NC}"

        if [[ -f "$ENCRYPT_KEY_FILE" ]]; then
            local key
            key=$(cat "$ENCRYPT_KEY_FILE")
            echo -e "  ${C_ORANGE}Key:${NC}         ${C_WHITE}${key}${NC}"
        fi
    fi
    echo ""

    # Traffic stats
    print_separator
    echo ""
    echo -e "  ${C_YELLOW}${BOLD}Network Stats:${NC}"
    show_traffic_stats
    echo ""

    # Recent connections
    print_separator
    echo ""
    echo -e "  ${C_MAGENTA}${BOLD}Recent Activity (last 20 lines):${NC}"
    echo ""
    journalctl -u "$SERVICE_NAME" --no-pager -n 20 2>/dev/null | while IFS= read -r line; do
        if echo "$line" | grep -qi "error\|fail\|exception"; then
            echo -e "  ${C_RED}${line}${NC}"
        elif echo "$line" | grep -qi "warn"; then
            echo -e "  ${C_YELLOW}${line}${NC}"
        elif echo "$line" | grep -qi "session\|connect\|accept\|start"; then
            echo -e "  ${C_GREEN}${line}${NC}"
        else
            echo -e "  ${C_GRAY}${line}${NC}"
        fi
    done
    echo ""

    press_enter
}

# ============================================================================
# LIVE LOGS
# ============================================================================

do_logs() {
    print_header
    echo -e "  ${C_CYAN}${BOLD}--- Live Tunnel Logs ---${NC}"
    echo -e "  ${C_GRAY}Press Ctrl+C to stop viewing logs${NC}"
    echo ""
    print_separator
    echo ""

    journalctl -u "$SERVICE_NAME" -f --no-pager 2>/dev/null | while IFS= read -r line; do
        if echo "$line" | grep -qi "error\|fail\|exception\|critical"; then
            echo -e "  ${C_RED}${line}${NC}"
        elif echo "$line" | grep -qi "warn\|timeout\|retry\|slow"; then
            echo -e "  ${C_YELLOW}${line}${NC}"
        elif echo "$line" | grep -qi "session.*init\|connect\|accept\|start\|success\|ready"; then
            echo -e "  ${C_GREEN}${line}${NC}"
        elif echo "$line" | grep -qi "encrypt\|key\|auth"; then
            echo -e "  ${C_CYAN}${line}${NC}"
        else
            echo -e "  ${C_WHITE}${line}${NC}"
        fi
    done
}

# ============================================================================
# SETTINGS MENU
# ============================================================================

do_settings() {
    while true; do
        print_header

        if ! is_installed; then
            msg_err "MasterDnsVPN is not installed."
            press_enter
            return
        fi

        echo -e "  ${C_CYAN}${BOLD}--- Settings ---${NC}"
        echo ""

        # Read current values
        local domain enc proto fwd_ip fwd_port ext_socks arq_rto arq_maxrto arq_win
        local max_req max_batch sock_buf sess_to sess_ci log_lvl udp_port

        domain=$(get_config_value "DOMAIN")
        enc=$(get_config_value "DATA_ENCRYPTION_METHOD")
        proto=$(get_config_value "PROTOCOL_TYPE")
        fwd_ip=$(get_config_value "FORWARD_IP")
        fwd_port=$(get_config_value "FORWARD_PORT")
        ext_socks=$(get_config_value "USE_EXTERNAL_SOCKS5")
        arq_rto=$(get_config_value "ARQ_INITIAL_RTO")
        arq_maxrto=$(get_config_value "ARQ_MAX_RTO")
        arq_win=$(get_config_value "ARQ_WINDOW_SIZE")
        max_req=$(get_config_value "MAX_CONCURRENT_REQUESTS")
        max_batch=$(get_config_value "MAX_PACKETS_PER_BATCH")
        sock_buf=$(get_config_value "SOCKET_BUFFER_SIZE")
        sess_to=$(get_config_value "SESSION_TIMEOUT")
        sess_ci=$(get_config_value "SESSION_CLEANUP_INTERVAL")
        log_lvl=$(get_config_value "LOG_LEVEL")
        udp_port=$(get_config_value "UDP_PORT")

        rainbow_line " 1) Domain:                $domain" 0
        rainbow_line " 2) Encryption Method:     $enc" 1
        rainbow_line " 3) Protocol Type:         $proto" 2
        rainbow_line " 4) UDP Port:              $udp_port" 3
        rainbow_line " 5) Forward IP:            $fwd_ip" 4
        rainbow_line " 6) Forward Port:          $fwd_port" 5
        rainbow_line " 7) External SOCKS5:       $ext_socks" 6
        rainbow_line " 8) ARQ Initial RTO:       $arq_rto" 7
        rainbow_line " 9) ARQ Max RTO:           $arq_maxrto" 8
        rainbow_line "10) ARQ Window Size:       $arq_win" 0
        rainbow_line "11) Max Concurrent Req:    $max_req" 1
        rainbow_line "12) Max Packets/Batch:     $max_batch" 2
        rainbow_line "13) Socket Buffer Size:    $sock_buf" 3
        rainbow_line "14) Session Timeout:       $sess_to" 4
        rainbow_line "15) Session Cleanup:       $sess_ci" 5
        rainbow_line "16) Log Level:             $log_lvl" 6
        echo ""
        rainbow_line "17) Re-test DNS Resolvers" 7
        rainbow_line "18) Show Encryption Key" 8
        rainbow_line "19) Show X-UI Outbound Config" 0
        echo ""
        rainbow_line " 0) Back to Main Menu" 1
        echo ""

        ask_input "Select option" "" SETTINGS_CHOICE

        case "$SETTINGS_CHOICE" in
            1)
                ask_input "New NS Record Domain" "$domain" NEW_VAL
                set_config_value "DOMAIN" "[\"${NEW_VAL}\"]"
                msg_ok "Domain updated. Restart required."
                ;;
            2)
                echo ""
                rainbow_line "1) XOR  2) ChaCha20  3) AES-128  4) AES-192  5) AES-256" 0
                ask_input "Encryption method" "$enc" NEW_VAL
                set_config_value "DATA_ENCRYPTION_METHOD" "$NEW_VAL"
                msg_ok "Encryption updated. Restart required."
                ;;
            3)
                echo ""
                rainbow_line "1) SOCKS5  2) TCP" 0
                ask_input "Protocol (1=SOCKS5, 2=TCP)" "" NEW_VAL
                case "$NEW_VAL" in
                    2) set_config_value "PROTOCOL_TYPE" "\"TCP\"" ;;
                    *) set_config_value "PROTOCOL_TYPE" "\"SOCKS5\"" ;;
                esac
                msg_ok "Protocol updated. Restart required."
                ;;
            4)
                ask_input "UDP Port" "$udp_port" NEW_VAL
                set_config_value "UDP_PORT" "$NEW_VAL"
                msg_ok "UDP Port updated. Restart required."
                ;;
            5)
                ask_input "Forward IP" "$fwd_ip" NEW_VAL
                set_config_value "FORWARD_IP" "\"${NEW_VAL}\""
                msg_ok "Forward IP updated. Restart required."
                ;;
            6)
                ask_input "Forward Port" "$fwd_port" NEW_VAL
                set_config_value "FORWARD_PORT" "$NEW_VAL"
                msg_ok "Forward Port updated. Restart required."
                ;;
            7)
                if ask_yes_no "Enable external SOCKS5 forwarding?" "n"; then
                    set_config_value "USE_EXTERNAL_SOCKS5" "true"
                else
                    set_config_value "USE_EXTERNAL_SOCKS5" "false"
                fi
                msg_ok "External SOCKS5 updated. Restart required."
                ;;
            8)
                ask_input "ARQ Initial RTO (seconds)" "$arq_rto" NEW_VAL
                set_config_value "ARQ_INITIAL_RTO" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            9)
                ask_input "ARQ Max RTO (seconds)" "$arq_maxrto" NEW_VAL
                set_config_value "ARQ_MAX_RTO" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            10)
                ask_input "ARQ Window Size" "$arq_win" NEW_VAL
                set_config_value "ARQ_WINDOW_SIZE" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            11)
                ask_input "Max Concurrent Requests" "$max_req" NEW_VAL
                set_config_value "MAX_CONCURRENT_REQUESTS" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            12)
                ask_input "Max Packets Per Batch" "$max_batch" NEW_VAL
                set_config_value "MAX_PACKETS_PER_BATCH" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            13)
                ask_input "Socket Buffer Size (bytes)" "$sock_buf" NEW_VAL
                set_config_value "SOCKET_BUFFER_SIZE" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            14)
                ask_input "Session Timeout (seconds)" "$sess_to" NEW_VAL
                set_config_value "SESSION_TIMEOUT" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            15)
                ask_input "Session Cleanup Interval (seconds)" "$sess_ci" NEW_VAL
                set_config_value "SESSION_CLEANUP_INTERVAL" "$NEW_VAL"
                msg_ok "Updated. Restart required."
                ;;
            16)
                echo ""
                rainbow_line "DEBUG / INFO / WARNING / ERROR / CRITICAL" 0
                ask_input "Log Level" "$log_lvl" NEW_VAL
                set_config_value "LOG_LEVEL" "\"${NEW_VAL}\""
                msg_ok "Updated. Restart required."
                ;;
            17)
                domain=$(get_config_value "DOMAIN")
                ask_input "Number of DNS resolvers" "10" DNS_CNT
                ask_input "Number of test workers" "30" DNS_WRK
                test_dns_resolvers "$domain" "$DNS_WRK" "$DNS_CNT" 3
                press_enter
                ;;
            18)
                if [[ -f "$ENCRYPT_KEY_FILE" ]]; then
                    echo ""
                    echo -e "  ${BG_BLUE}${BOLD}${C_WHITE}  $(cat "$ENCRYPT_KEY_FILE")  ${NC}"
                else
                    msg_err "Key file not found"
                fi
                press_enter
                ;;
            19)
                show_xui_outbound
                press_enter
                ;;
            0|"")
                return
                ;;
        esac

        # Ask to restart after settings change
        if [[ "$SETTINGS_CHOICE" =~ ^[0-9]+$ ]] && [[ "$SETTINGS_CHOICE" -ge 1 && "$SETTINGS_CHOICE" -le 16 ]]; then
            echo ""
            if ask_yes_no "Restart tunnel now to apply changes?"; then
                systemctl restart "$SERVICE_NAME"
                sleep 2
                if is_running; then
                    msg_ok "Tunnel restarted"
                else
                    msg_err "Restart failed"
                fi
            fi
            press_enter
        fi
    done
}

show_xui_outbound() {
    echo ""
    print_separator
    echo ""
    echo -e "  ${C_ORANGE}${BOLD}X-UI Outbound Configuration:${NC}"
    echo ""
    echo -e "  ${C_GRAY}Add this as an Outbound in your X-UI panel.${NC}"
    echo -e "  ${C_GRAY}Then create a routing rule to send traffic through this outbound.${NC}"
    echo ""
    echo -e "  ${C_WHITE}${BOLD}{${NC}"
    echo -e "  ${C_CYAN}  \"tag\"${NC}: ${C_GREEN}\"mdvpn-dns-tunnel\"${NC},"
    echo -e "  ${C_CYAN}  \"protocol\"${NC}: ${C_GREEN}\"socks\"${NC},"
    echo -e "  ${C_CYAN}  \"settings\"${NC}: {"
    echo -e "  ${C_CYAN}    \"servers\"${NC}: [{"
    echo -e "  ${C_CYAN}      \"address\"${NC}: ${C_GREEN}\"127.0.0.1\"${NC},"
    echo -e "  ${C_CYAN}      \"port\"${NC}: ${C_YELLOW}1080${NC},"
    echo -e "  ${C_CYAN}      \"users\"${NC}: [{"
    echo -e "  ${C_CYAN}        \"user\"${NC}: ${C_GREEN}\"master_dns_vpn\"${NC},"
    echo -e "  ${C_CYAN}        \"pass\"${NC}: ${C_GREEN}\"master_dns_vpn\"${NC}"
    echo -e "  ${C_WHITE}      }]"
    echo -e "  ${C_WHITE}    }]"
    echo -e "  ${C_WHITE}  }"
    echo -e "  ${C_WHITE}${BOLD}}${NC}"
    echo ""
    echo -e "  ${C_YELLOW}${BOLD}Important Notes:${NC}"
    echo -e "  ${C_GRAY}1. The client (MasterDnsVPN Client) runs on the user's machine${NC}"
    echo -e "  ${C_GRAY}2. Client creates a local SOCKS5 proxy on 127.0.0.1:1080${NC}"
    echo -e "  ${C_GRAY}3. X-UI should use this outbound to route traffic through DNS tunnel${NC}"
    echo -e "  ${C_GRAY}4. DNS tunnel bypasses IP blocking by routing through DNS resolvers${NC}"
    echo ""
    echo -e "  ${C_CYAN}${BOLD}Routing Rule Example:${NC}"
    echo ""
    echo -e "  ${C_WHITE}${BOLD}{${NC}"
    echo -e "  ${C_CYAN}  \"type\"${NC}: ${C_GREEN}\"field\"${NC},"
    echo -e "  ${C_CYAN}  \"outboundTag\"${NC}: ${C_GREEN}\"mdvpn-dns-tunnel\"${NC},"
    echo -e "  ${C_CYAN}  \"network\"${NC}: ${C_GREEN}\"tcp,udp\"${NC}"
    echo -e "  ${C_WHITE}${BOLD}}${NC}"
    echo ""
    print_separator
}

# ============================================================================
# UNINSTALL
# ============================================================================

do_uninstall() {
    print_header

    if ! is_installed; then
        msg_err "MasterDnsVPN is not installed."
        press_enter
        return
    fi

    echo -e "  ${C_RED}${BOLD}--- Uninstall MasterDnsVPN ---${NC}"
    echo ""
    msg_warn "This will completely remove MasterDnsVPN from this server."
    echo ""

    if ! ask_yes_no "Are you sure you want to uninstall?" "n"; then
        msg_info "Cancelled."
        press_enter
        return
    fi

    if ! ask_yes_no "REALLY sure? This cannot be undone!" "n"; then
        msg_info "Cancelled."
        press_enter
        return
    fi

    msg_info "Stopping service..."
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    systemctl disable "$SERVICE_NAME" 2>/dev/null || true

    msg_info "Removing service file..."
    rm -f "$SERVICE_FILE"
    systemctl daemon-reload

    msg_info "Removing installation directory..."
    rm -rf "$INSTALL_DIR"

    msg_info "Removing shortcut..."
    rm -f "$SHORTCUT_PATH"

    msg_info "Removing log file..."
    rm -f "$LOG_FILE"

    echo ""
    msg_ok "MasterDnsVPN has been completely removed."
    press_enter
}

# ============================================================================
# UPDATE
# ============================================================================

do_update() {
    print_header

    if ! is_installed; then
        msg_err "MasterDnsVPN is not installed."
        press_enter
        return
    fi

    echo -e "  ${C_CYAN}${BOLD}--- Update MasterDnsVPN ---${NC}"
    echo ""
    msg_info "Checking for updates..."

    cd "$INSTALL_DIR"

    # Backup config
    [[ -f "$CONFIG_FILE" ]] && cp "$CONFIG_FILE" "${CONFIG_FILE}.update_bak"
    [[ -f "$ENCRYPT_KEY_FILE" ]] && cp "$ENCRYPT_KEY_FILE" "${ENCRYPT_KEY_FILE}.update_bak"

    ARCH=$(uname -m)
    [[ -f /etc/os-release ]] && . /etc/os-release || true

    if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
        DL_URL="https://github.com/masterking32/MasterDnsVPN/releases/latest/download/MasterDnsVPN_Server_Linux_ARM64.zip"
        PREFIX="MasterDnsVPN_Server_Linux_ARM64"
    elif [[ "$ARCH" == "x86_64" ]]; then
        LEGACY=0
        [[ "${ID:-}" == "ubuntu" && ${VERSION_ID%%.*} -le 20 ]] && LEGACY=1
        [[ "${ID:-}" == "debian" && ${VERSION_ID%%.*} -le 11 ]] && LEGACY=1
        if [[ $LEGACY -eq 1 ]]; then
            DL_URL="https://github.com/masterking32/MasterDnsVPN/releases/latest/download/MasterDnsVPN_Server_Linux-Legacy_AMD64.zip"
            PREFIX="MasterDnsVPN_Server_Linux-Legacy_AMD64"
        else
            DL_URL="https://github.com/masterking32/MasterDnsVPN/releases/latest/download/MasterDnsVPN_Server_Linux_AMD64.zip"
            PREFIX="MasterDnsVPN_Server_Linux_AMD64"
        fi
    else
        msg_fatal "Unsupported architecture: $ARCH"
    fi

    msg_info "Downloading latest version..."
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true

    wget -qO "server.zip" "$DL_URL" || msg_fatal "Download failed!"
    unzip -q -o "server.zip" && rm -f "server.zip"

    EXECUTABLE=$(ls -t ${PREFIX}_v* 2>/dev/null | head -n 1)
    [[ -z "$EXECUTABLE" ]] && msg_fatal "Binary not found!"
    chmod +x "$EXECUTABLE"

    # Restore config
    [[ -f "${CONFIG_FILE}.update_bak" ]] && mv -f "${CONFIG_FILE}.update_bak" "$CONFIG_FILE"
    [[ -f "${ENCRYPT_KEY_FILE}.update_bak" ]] && mv -f "${ENCRYPT_KEY_FILE}.update_bak" "$ENCRYPT_KEY_FILE"

    # Update service file
    cat > "$SERVICE_FILE" <<SVCEOF
[Unit]
Description=MasterDnsVPN DNS Tunnel Server
After=network.target

[Service]
Type=simple
WorkingDirectory=$INSTALL_DIR
ExecStart=$INSTALL_DIR/$EXECUTABLE
Restart=always
RestartSec=5
User=root
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
SVCEOF

    systemctl daemon-reload
    systemctl start "$SERVICE_NAME"

    sleep 2
    if is_running; then
        msg_ok "Update successful! Tunnel is running."
    else
        msg_err "Update completed but service failed to start."
    fi

    press_enter
}

# ============================================================================
# MAIN MENU
# ============================================================================

main_menu() {
    while true; do
        print_header

        # Show tunnel status if installed
        if is_installed; then
            show_status_badge
            echo ""
        fi

        echo -e "  ${C_CYAN}${BOLD}Main Menu:${NC}"
        echo ""

        rainbow_line " 1) Install Tunnel" 0
        rainbow_line " 2) Start Tunnel" 1
        rainbow_line " 3) Stop Tunnel" 2
        rainbow_line " 4) Restart Tunnel" 3
        rainbow_line " 5) Tunnel Status & Dashboard" 4
        rainbow_line " 6) Live Logs" 5
        rainbow_line " 7) Settings" 6
        rainbow_line " 8) Update Server" 7
        rainbow_line " 9) Uninstall" 8
        echo ""
        rainbow_line " 0) Exit" 0
        echo ""

        ask_input "Select option" "" CHOICE

        case "$CHOICE" in
            1) do_install ;;
            2) do_start ;;
            3) do_stop ;;
            4) do_restart ;;
            5) do_status ;;
            6) do_logs ;;
            7) do_settings ;;
            8) do_update ;;
            9) do_uninstall ;;
            0|"")
                echo ""
                msg_info "Goodbye!"
                echo ""
                exit 0
                ;;
            *)
                msg_err "Invalid option"
                sleep 1
                ;;
        esac
    done
}

# ============================================================================
# ENTRY POINT
# ============================================================================

check_root
main_menu
