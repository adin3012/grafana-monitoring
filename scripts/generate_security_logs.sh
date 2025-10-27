#!/bin/bash

# Script to generate sample security logs for testing

LOG_DIR="../logs"
SECURITY_LOG="$LOG_DIR/security_events.log"

# Create logs directory if it doesn't exist
mkdir -p "$LOG_DIR"

echo "Starting security log generation..."
echo "Logs will be written to: $SECURITY_LOG"
echo "Press Ctrl+C to stop"

# Function to generate random IP
generate_ip() {
    echo "$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256))"
}

# Function to generate random username
generate_username() {
    users=("admin" "root" "user1" "testuser" "john" "alice" "bob" "attacker" "scanner")
    echo "${users[$RANDOM % ${#users[@]}]}"
}

# Main loop
while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    IP=$(generate_ip)
    USERNAME=$(generate_username)
    
    # Generate different types of security events
    EVENT_TYPE=$((RANDOM % 10))
    
    case $EVENT_TYPE in
        0|1|2)
            # SSH Failed Login (most common)
            echo "$TIMESTAMP WARNING SSH failed login attempt from $IP for user $USERNAME" >> "$SECURITY_LOG"
            ;;
        3)
            # SSH Successful Login
            echo "$TIMESTAMP INFO SSH successful login from $IP for user $USERNAME" >> "$SECURITY_LOG"
            ;;
        4)
            # Failed sudo attempt
            echo "$TIMESTAMP WARNING Failed sudo attempt by user $USERNAME from $IP" >> "$SECURITY_LOG"
            ;;
        5)
            # Successful sudo
            echo "$TIMESTAMP INFO Successful sudo execution by user $USERNAME: command=/usr/bin/apt-get" >> "$SECURITY_LOG"
            ;;
        6)
            # Port scan detected
            echo "$TIMESTAMP CRITICAL Port scan detected from $IP targeting ports 22,80,443,3306,5432" >> "$SECURITY_LOG"
            ;;
        7)
            # Suspicious file access
            echo "$TIMESTAMP WARNING Suspicious file access: user $USERNAME accessed /etc/shadow from $IP" >> "$SECURITY_LOG"
            ;;
        8)
            # Brute force pattern
            for i in {1..5}; do
                echo "$TIMESTAMP ERROR SSH brute force attempt from $IP for user $USERNAME" >> "$SECURITY_LOG"
                sleep 0.1
            done
            ;;
        9)
            # Critical system modification
            echo "$TIMESTAMP CRITICAL System file modification detected: /etc/passwd modified by user $USERNAME" >> "$SECURITY_LOG"
            ;;
    esac
    
    # Random sleep between events (1-10 seconds)
    sleep $((RANDOM % 10 + 1))
done
