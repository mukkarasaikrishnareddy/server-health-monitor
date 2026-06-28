#!/bin/bash

# ==============================================================================
# Script Name: monitor.sh
# Description: Automates server health tracking (CPU, RAM, Disk, Uptime, Processes)
# Author: Sai Krishna Reddy Mukkara
# ==============================================================================

# Define variables
REPORT_FILE="/tmp/server_health_$(date +%F).txt"
EMAIL_TO="rockstarkid2006@gmail.com"

# 1. Start the report and build the header
echo "========================================" > "$REPORT_FILE"
echo " Server Health Report - $(date)" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"

# 2. System Uptime
echo -e "\n--- System Uptime ---" >> "$REPORT_FILE"
uptime -p >> "$REPORT_FILE"

# 3. Logged-in Users
echo -e "\n--- Logged-in Users ---" >> "$REPORT_FILE"
who >> "$REPORT_FILE"

# 4. Disk Usage (Root Partition)
echo -e "\n--- Disk Usage (Root Partition) ---" >> "$REPORT_FILE"
df -h / >> "$REPORT_FILE"

# 5. Memory (RAM) Usage Calculation
echo -e "\n--- Memory (RAM) Usage ---" >> "$REPORT_FILE"
free -m | awk 'NR==2 {printf "Memory Used: %sMB / %sMB (%.2f%%)\n", $3, $2, $3*100/$2}' >> "$REPORT_FILE"

# 6. CPU Load Average (Directly from /proc/loadavg)
echo -e "\n--- CPU Load Average (1 min) ---" >> "$REPORT_FILE"
cat /proc/loadavg | awk '{print "Current Load: " $1}' >> "$REPORT_FILE"

# 7. Top 5 Processes consuming the most memory
echo -e "\n--- Top 5 Processes (By Memory) ---" >> "$REPORT_FILE"
ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%mem | head -n 6 >> "$REPORT_FILE"

echo -e "\n========================================" >> "$REPORT_FILE"

# Send the email using msmtp
{
  echo "Subject: Daily Server Health Report - $(date +%F)"
  echo "To: $EMAIL_TO"
  echo ""
  cat "$REPORT_FILE"
} | msmtp "$EMAIL_TO"

# Clean up the temporary file so we don't clutter the server
rm "$REPORT_FILE"
