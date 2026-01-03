#!/bin/bash

THRESHOLD=80
ADMIN_EMAIL="admin@example.com"
LOGFILE="/var/log/disk_monitor.log"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

print_message() {
    local color="$1"
    local message="$2"
    echo -e "${color}${message}${NC}"
}

log_to_file() {
    local message="$1"
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] $message" >> "$LOGFILE"
}

check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_message "$YELLOW" "Note: Not running as root. Some disks may not be visible."
        print_message "$YELLOW" "Tip: Use 'sudo $0' for complete disk information."
        echo ""
        return 1
    fi
    return 0
}

setup_logging() {
    print_message "$BLUE" "Setting up logging system..."
    touch "$LOGFILE" 2>/dev/null

    if [[ $? -ne 0 ]]; then
        print_message "$YELLOW" "Warning: Cannot write to $LOGFILE"
        LOGFILE="/tmp/disk_monitor_$(date +%Y%m%d_%H%M%S).log"
        print_message "$YELLOW" "Using: $LOGFILE instead"
    fi

    echo "================================================" >> "$LOGFILE"
    echo "DISK MONITOR LOG - Started: $(date)" >> "$LOGFILE"
    echo "Hostname: $(hostname)" >> "$LOGFILE"
    echo "User: $(whoami)" >> "$LOGFILE"
    echo "Threshold: ${THRESHOLD}%" >> "$LOGFILE"
    echo "================================================" >> "$LOGFILE"
    echo "" >> "$LOGFILE"

    print_message "$GREEN" " Logging initialized"
}

show_system_info() {
    print_message "$PURPLE" "========================================"
    print_message "$PURPLE" "       SYSTEM INFORMATION"
    print_message "$PURPLE" "========================================"
    print_message "$CYAN" "Computer Name: $(hostname)"
    print_message "$CYAN" "Logged in as: $(whoami)"
    local uptime_info=$(uptime -p | sed 's/up //')
    print_message "$CYAN" "System Uptime: $uptime_info"
    print_message "$CYAN" "Current Time: $(date)"
    echo ""
}

show_memory_info() {
    print_message "$BLUE" "--- Memory Usage ---"
    local total_mem=$(free -h | awk '/^Mem:/ {print $2}')
    local used_mem=$(free -h | awk '/^Mem:/ {print $3}')
    local free_mem=$(free -h | awk '/^Mem:/ {print $4}')
    local mem_percent=$(free | awk '/^Mem:/ {printf "%.1f", ($3/$2)*100}')
    print_message "$CYAN" "Total: $total_mem | Used: $used_mem | Free: $free_mem"

    local bars=$(( $(echo "$mem_percent/5" | bc) ))
    local bar="["
    for ((i=0; i<20; i++)); do
        if [[ $i -lt $bars ]]; then
            bar+="█"
        else
            bar+="░"
        fi
    done
    bar+="] ${mem_percent}%"

    if (( $(echo "$mem_percent > 80" | bc -l) )); then
        print_message "$RED" "Memory: $bar"
    elif (( $(echo "$mem_percent > 60" | bc -l) )); then
        print_message "$YELLOW" "Memory: $bar"
    else
        print_message "$GREEN" "Memory: $bar"
    fi
    echo ""
}

check_disk_usage() {
    print_message "$PURPLE" "========================================"
    print_message "$PURPLE" "     DISK USAGE ANALYSIS"
    print_message "$PURPLE" "========================================"
    print_message "$CYAN" "Alert Threshold: ${THRESHOLD}%"
    echo ""

    local total_partitions=0
    local critical_partitions=0
    local ok_partitions=0

    df -h -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | tail -n +2 | while read line; do
        ((total_partitions++))

        local filesystem=$(echo "$line" | awk '{print $1}')
        local total_size=$(echo "$line" | awk '{print $2}')
        local used=$(echo "$line" | awk '{print $3}')
        local available=$(echo "$line" | awk '{print $4}')
        local use_percent=$(echo "$line" | awk '{print $5}' | tr -d '%')
        local mount_point=$(echo "$line" | awk '{print $6}')

        if [[ -z "$use_percent" ]] || ! [[ "$use_percent" =~ ^[0-9]+$ ]]; then
            continue
        fi

        local status_msg="Partition: $filesystem"
        local detail_msg="Mount: $mount_point | Size: $total_size | Used: $used | Free: $available"

        if [[ $use_percent -ge $THRESHOLD ]]; then
            ((critical_partitions++))
            print_message "$RED" "  ALERT: $status_msg is ${use_percent}% FULL!"
            print_message "$RED" "   $detail_msg"
            log_to_file "ALERT: $mount_point ($filesystem) at ${use_percent}%"

            if [[ "$mount_point" == "/" ]] || [[ "$mount_point" == "/home" ]]; then
                print_message "$YELLOW" "   Top large directories:"
                du -h "$mount_point" --max-depth=1 2>/dev/null | sort -rh | head -4 | tail -3 | while read dir_size dir_name; do
                    print_message "$YELLOW" "   • $dir_size - $dir_name"
                done
            fi
        else
            ((ok_partitions++))
            if [[ $use_percent -gt 50 ]]; then
                print_message "$YELLOW" "  Info: $status_msg is ${use_percent}% used"
            else
                print_message "$GREEN" " OK: $status_msg is ${use_percent}% used"
            fi
            print_message "$CYAN" "   $detail_msg"
            log_to_file "OK: $mount_point at ${use_percent}%"
        fi
        echo ""
    done

    print_message "$BLUE" "--- Summary ---"
    print_message "$CYAN" "Total partitions checked: $total_partitions"

    if [[ $critical_partitions -gt 0 ]]; then
        print_message "$RED" "Critical partitions: $critical_partitions "
    else
        print_message "$GREEN" "Critical partitions: $critical_partitions "
    fi

    print_message "$GREEN" "Healthy partitions: $ok_partitions"
    echo ""
}

show_cleanup_tips() {
    print_message "$PURPLE" "========================================"
    print_message "$PURPLE" "     DISK CLEANUP SUGGESTIONS"
    print_message "$PURPLE" "========================================"
    print_message "$YELLOW" "If disks are full, try these commands:"
    echo ""
    print_message "$CYAN" "1. Clean package cache:"
    echo "   sudo apt clean"
    echo "   sudo yum clean all"
    echo ""
    print_message "$CYAN" "2. Remove old log files:"
    echo "   sudo journalctl --vacuum-time=7d"
    echo ""
    print_message "$CYAN" "3. Find large files:"
    echo "   sudo find / -type f -exec du -h {} + 2>/dev/null | sort -rh | head -10"
    echo ""
    print_message "$CYAN" "4. Check large directories:"
    echo "   sudo du -h --max-depth=1 / 2>/dev/null | sort -rh"
    echo ""
}

main() {
    clear
    print_message "$PURPLE" "╔══════════════════════════════════════════╗"
    print_message "$PURPLE" "║    DISK SPACE MONITOR - STUDENT PROJECT  ║"
    print_message "$PURPLE" "║         SYSTEM ADMINISTRATION           ║"
    print_message "$PURPLE" "╚══════════════════════════════════════════╝"
    echo ""

    local start_time=$(date +%s)
    setup_logging
    check_root
    show_system_info
    show_memory_info
    check_disk_usage
    show_cleanup_tips

    local end_time=$(date +%s)
    local execution_time=$((end_time - start_time))

    print_message "$GREEN" "========================================"
    print_message "$GREEN" "✓ Scan completed in ${execution_time} seconds"
    print_message "$GREEN" "✓ Log saved to: $LOGFILE"
    print_message "$GREEN" "========================================"

    log_to_file "Scan completed in ${execution_time} seconds"
    echo "" >> "$LOGFILE"
}

main
