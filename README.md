# Disk Space Monitor & Alert System

A professional Bash-based Disk Space Monitoring tool designed for **Linux System Administration**, **Operating Systems projects**, and **SOC / Blue Team fundamentals**.  
This script monitors disk and memory usage, highlights critical partitions, and logs system status in a clean, color-coded format.

---

## 📌 Project Overview

The **Disk Space Monitor & Alert System** is a terminal-based Bash script that helps system administrators and students monitor disk usage efficiently.  
It checks all mounted partitions, detects high disk usage, displays system health, and provides cleanup suggestions.

This project is suitable for:
- Operating Systems (OS) Subject
- Linux System Administration
- Shell Scripting
- Cybersecurity (SOC / Blue Team basics)

---

##  Features
-  Disk usage monitoring for all mounted partitions  
-  Automatic exclusion of `tmpfs`, `devtmpfs`, and virtual filesystems  
-  Threshold-based disk usage alerts (default: 80%)  
-  Memory usage display with graphical bar  
-  Color-coded terminal output (Green / Yellow / Red)  
-  Detailed logging with timestamps  
-  Shows largest directories for `/` and `/home`  
-  Built-in disk cleanup suggestions  

---

## 🛠️ Technologies Used

- Bash Shell Scripting  
- Linux Commands: `df`, `du`, `free`, `awk`, `sort`  
- ANSI Color Codes  
- Linux File System Concepts  

---

Configuration
You can modify these variables inside the script:
THRESHOLD=80
ADMIN_EMAIL="admin@example.com"
LOGFILE="/var/log/disk_monitor.log"

THRESHOLD → Disk usage limit for alerts
ADMIN_EMAIL → Email for notifications (optional)
LOGFILE → Log file location

---
Output Explanation
🟢 Green → Disk usage is healthy
🟡 Yellow → Moderate usage (warning)
🔴 Red → Critical disk usage
Memory usage displayed as a progress bar
Largest directories shown for quick cleanup

---

How to Run the Script

1️. Clone the Repository:-->  git clone https://github.com/Sahil200520/Disk-Space-Alert-System.git
2. Go to Project Directory:--> cd Disk-Space-Alert-System
3. Give Execute Permission:--> chmod +x disk_monitor.sh
4. Run the Script:--> ./disk_monitor.sh

---

Disk Cleanup Suggestions
The script provides helpful cleanup commands such as:

sudo apt clean
sudo journalctl --vacuum-time=7d
sudo du -h --max-depth=1 /
