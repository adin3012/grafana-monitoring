#!/bin/bash

# Script to generate sample application logs

LOG_DIR="../logs"
APP_LOG="$LOG_DIR/application.log"

# Create logs directory if it doesn't exist
mkdir -p "$LOG_DIR"

echo "Starting application log generation..."
echo "Logs will be written to: $APP_LOG"
echo "Press Ctrl+C to stop"

# Function to generate random endpoint
generate_endpoint() {
    endpoints=("/api/users" "/api/orders" "/api/products" "/api/auth" "/api/payment" "/health" "/metrics")
    echo "${endpoints[$RANDOM % ${#endpoints[@]}]}"
}

# Function to generate random status code
generate_status() {
    # 70% success, 20% client error, 10% server error
    RAND=$((RANDOM % 100))
    if [ $RAND -lt 70 ]; then
        echo "200"
    elif [ $RAND -lt 90 ]; then
        codes=("400" "401" "403" "404")
        echo "${codes[$RANDOM % ${#codes[@]}]}"
    else
        codes=("500" "502" "503")
        echo "${codes[$RANDOM % ${#codes[@]}]}"
    fi
}

# Main loop
while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    ENDPOINT=$(generate_endpoint)
    STATUS=$(generate_status)
    RESPONSE_TIME=$((RANDOM % 1000 + 10))
    
    # Log format: timestamp level endpoint status response_time
    if [ "$STATUS" = "200" ]; then
        echo "$TIMESTAMP INFO Request to $ENDPOINT completed with status $STATUS in ${RESPONSE_TIME}ms" >> "$APP_LOG"
    elif [[ "$STATUS" =~ ^4 ]]; then
        echo "$TIMESTAMP WARNING Request to $ENDPOINT failed with status $STATUS in ${RESPONSE_TIME}ms" >> "$APP_LOG"
    else
        echo "$TIMESTAMP ERROR Request to $ENDPOINT failed with status $STATUS in ${RESPONSE_TIME}ms" >> "$APP_LOG"
    fi
    
    # Random sleep between events (0.5-3 seconds)
    sleep $(awk -v min=0.5 -v max=3 'BEGIN{srand(); print min+rand()*(max-min)}')
done
