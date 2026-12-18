#!/bin/bash

# ==============================================================================
# Project Title: System Health Check & Report Generator
# Course: CSC222-L Operating System Lab (Iqra University)
# Environment: Fedora Linux (on Oracle VirtualBox)
# ==============================================================================

# --- LAB 2: Read-only Variables & Arrays ---
readonly REPORT_DIR="./reports"
readonly LOG_FILE="./reports/activity.log"
readonly CPU_LIMIT=80
readonly MEM_LIMIT=80
readonly DISK_LIMIT=80

# Array to store monitored components (Lab 2 Concept)
COMPONENTS=("CPU" "Memory (RAM)" "Disk Storage" "Network" "Processes" "Users")

# Create reports directory if it does not exist (Lab 1 & Lab 6)
mkdir -p "$REPORT_DIR"
touch "$LOG_FILE"

# Colors for Terminal UI
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# --- LAB 4: Functions ---

# Helper function to log user actions using I/O Redirection >> (Lab 5)
log_action() {
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$TIMESTAMP] $1" >> "$LOG_FILE"
}

# 1. CPU Monitoring
check_cpu() {
    echo -e "\n${CYAN}--- 1. CPU Monitoring ---${NC}"
    # Command Substitution (Lab 5)
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}' | cut -d. -f1)
    LOAD_AVG=$(uptime | awk -F'load average:' '{ print $2 }')
    
    echo "CPU Usage    : ${CPU_USAGE}%"
    echo "Load Average :${LOAD_AVG}"
    
    # Relational Operator -ge and if-else (Lab 3 & Lab 4)
    if [ "$CPU_USAGE" -ge "$CPU_LIMIT" ]; then
        echo -e "${RED}[ALERT] High CPU Usage!${NC}"
    else
        echo -e "${GREEN}[OK] CPU Usage is normal.${NC}"
    fi
    log_action "Checked CPU Usage (${CPU_USAGE}%)"
}

# 2. Memory (RAM) Monitoring
check_memory() {
    echo -e "\n${CYAN}--- 2. Memory (RAM) Monitoring ---${NC}"
    free -h
    MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
    echo "Memory Used: ${MEM_USAGE}%"
    
    if [ "$MEM_USAGE" -ge "$MEM_LIMIT" ]; then
        echo -e "${RED}[ALERT] High Memory Usage!${NC}"
    else
        echo -e "${GREEN}[OK] Memory Usage is normal.${NC}"
    fi
    log_action "Checked Memory Usage (${MEM_USAGE}%)"
}

# 3. Disk Monitoring
check_disk() {
    echo -e "\n${CYAN}--- 3. Disk Storage Monitoring ---${NC}"
    df -h --output=source,size,used,avail,pcent,target | grep -v "tmpfs"
    DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
    
    if [ "$DISK_USAGE" -ge "$DISK_LIMIT" ]; then
        echo -e "${RED}[ALERT] Root Disk Space Critical (${DISK_USAGE}%)!${NC}"
    else
        echo -e "${GREEN}[OK] Disk Space is healthy (${DISK_USAGE}% used).${NC}"
    fi
    log_action "Checked Disk Usage (${DISK_USAGE}%)"
}

# 4. Network Monitoring
check_network() {
    echo -e "\n${CYAN}--- 4. Network Monitoring ---${NC}"
    echo "IP Address(es): $(hostname -I)"
    echo "Checking Internet Connectivity (Ping)..."
    if ping -c 2 8.8.8.8 &> /dev/null; then
        echo -e "${GREEN}[OK] Internet is Connected.${NC}"
    else
        echo -e "${RED}[ALERT] No Internet Connection!${NC}"
    fi
    log_action "Checked Network Connectivity"
}

# 5. Process Monitoring
check_processes() {
    echo -e "\n${CYAN}--- 5. Top 5 CPU-Consuming Processes ---${NC}"
    ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%cpu | head -n 6
    log_action "Viewed Top 5 Processes"
}

# 6. System Information
check_sysinfo() {
    echo -e "\n${CYAN}--- 6. System Information ---${NC}"
    echo "Hostname : $(hostname)"
    echo "OS       : $(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')"
    echo "Kernel   : $(uname -r)"
    echo "Uptime   : $(uptime -p)"
    log_action "Viewed System Information"
}

# 7. User Activity Monitoring
check_users() {
    echo -e "\n${CYAN}--- 7. Logged-in Users ---${NC}"
    who
    USER_COUNT=$(who | wc -l)
    echo "Total Active Users: $USER_COUNT"
    log_action "Checked Logged-in Users ($USER_COUNT active)"
}

# 8. Complete Health Analysis (Uses Loop, Arrays, Arithmetic & if-elif-else)
health_analysis() {
    echo -e "\n${CYAN}--- 8. Complete Health Analysis ---${NC}"
    echo "Scanning Components:"
    # For loop over Array (Lab 2 & Lab 4)
    for item in "${COMPONENTS[@]}"; do
        echo "  -> Checking $item..."
    done

    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}' | cut -d. -f1)
    MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
    DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')

    WARNINGS=0
    # Arithmetic using expr (Lab 3)
    if [ "$CPU_USAGE" -ge "$CPU_LIMIT" ]; then
        WARNINGS=$(expr $WARNINGS + 1)
    fi
    if [ "$MEM_USAGE" -ge "$MEM_LIMIT" ]; then
        WARNINGS=$(expr $WARNINGS + 1)
    fi
    if [ "$DISK_USAGE" -ge "$DISK_LIMIT" ]; then
        WARNINGS=$(expr $WARNINGS + 1)
    fi

    echo "-----------------------------------------"
    if [ "$WARNINGS" -eq 0 ]; then
        STATUS="HEALTHY"
        echo -e "Overall System Status: ${GREEN}${STATUS}${NC}"
    elif [ "$WARNINGS" -eq 1 ]; then
        STATUS="WARNING"
        echo -e "Overall System Status: ${YELLOW}${STATUS}${NC}"
    else
        STATUS="CRITICAL"
        echo -e "Overall System Status: ${RED}${STATUS}${NC}"
    fi
    log_action "Performed Health Analysis (Status: $STATUS)"
}

# 9. Generate System Report (I/O Redirection > and Here Document <<EOF - Lab 5)
generate_report() {
    TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
    REPORT_FILE="${REPORT_DIR}/health_report_${TIMESTAMP}.txt"
    
    # Saving report using Output Redirection (>)
    {
        cat << EOF
=========================================
        SYSTEM HEALTH REPORT
        Generated: $(date)
=========================================
EOF
        check_sysinfo
        check_cpu
        check_memory
        check_disk
        check_network
        check_processes
        check_users
        health_analysis
    } > "$REPORT_FILE"
    
    # Remove ANSI color codes from saved file for clean text
    sed -i 's/\x1b\[[0-9;]*m//g' "$REPORT_FILE"
    
    echo -e "\n${GREEN}[SUCCESS] Report generated: $REPORT_FILE${NC}"
    log_action "Generated report: $REPORT_FILE"
}

# 10. File & Report Management (Lab 5 & Lab 6: ls, cat -b, wc -l <, mv, rm)
manage_reports() {
    echo -e "\n${CYAN}--- 10. Report & File Management ---${NC}"
    echo "Available Reports in $REPORT_DIR:"
    ls -l "$REPORT_DIR"
    
    echo -e "\n1. View Report (with line numbers & word count)"
    echo "2. Rename a Report (mv)"
    echo "3. Delete a Report (rm)"
    echo "4. Back to Main Menu"
    read -p "Choose action [1-4]: " r_choice

    case $r_choice in
        1)
            read -p "Enter report filename to view: " fname
            if [ -f "$REPORT_DIR/$fname" ]; then
                # cat -b from Lab 6
                cat -b "$REPORT_DIR/$fname"
                # Input redirection (<) from Lab 5
                LINE_COUNT=$(wc -l < "$REPORT_DIR/$fname")
                echo -e "\n${CYAN}Total Lines (via input redirection): $LINE_COUNT${NC}"
            else
                echo -e "${RED}File not found!${NC}"
            fi
            ;;
        2)
            read -p "Enter current filename: " oldname
            read -p "Enter new filename: " newname
            if [ -f "$REPORT_DIR/$oldname" ]; then
                mv "$REPORT_DIR/$oldname" "$REPORT_DIR/$newname"
                echo -e "${GREEN}File renamed successfully!${NC}"
                log_action "Renamed report $oldname to $newname"
            else
                echo -e "${RED}File not found!${NC}"
            fi
            ;;
        3)
            read -p "Enter filename to delete: " dname
            if [ -f "$REPORT_DIR/$dname" ]; then
                rm -i "$REPORT_DIR/$dname"
                echo -e "${GREEN}Operation completed.${NC}"
                log_action "Deleted report $dname"
            else
                echo -e "${RED}File not found!${NC}"
            fi
            ;;
        4) return ;;
        *) echo -e "${RED}Invalid choice.${NC}" ;;
    esac
}

# --- Main Menu Loop (while & case - Lab 4) ---
while true; do
    echo -e "\n${CYAN}=========================================${NC}"
    echo -e "     SYSTEM HEALTH MONITORING TOOL"
    echo -e "${CYAN}=========================================${NC}"
    echo " 1. CPU Monitoring"
    echo " 2. Memory (RAM) Monitoring"
    echo " 3. Disk Storage Monitoring"
    echo " 4. Network Monitoring"
    echo " 5. Process Monitoring"
    echo " 6. System Information"
    echo " 7. User Activity"
    echo " 8. Complete Health Analysis"
    echo " 9. Generate System Report (TXT)"
    echo "10. Manage Previous Reports (View/Rename/Delete)"
    echo " 0. Exit"
    echo -e "${CYAN}=========================================${NC}"
    read -p "Select an option [0-10]: " choice

    case $choice in
        1) check_cpu ;;
        2) check_memory ;;
        3) check_disk ;;
        4) check_network ;;
        5) check_processes ;;
        6) check_sysinfo ;;
        7) check_users ;;
        8) health_analysis ;;
        9) generate_report ;;
        10) manage_reports ;;
        0) 
            echo "Exiting... Goodbye!"
            log_action "User exited the program"
            exit 0 
            ;;
        *) echo -e "${RED}Invalid option! Please enter 0-10.${NC}" ;;
    esac
done