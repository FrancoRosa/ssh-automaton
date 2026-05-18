#!/bin/bash

# Ensure sshpass is available
if ! command -v sshpass &> /dev/null
then
    echo "sshpass could not be found, please install it (e.g., sudo apt install sshpass)."
    exit 1
fi

# Read password from .env
if [ ! -f .env ]; then
    echo ".env file not found."
    exit 1
fi

PASSWORD=$(head -n 1 .env | tr -d '\r\n')
export SSHPASS="$PASSWORD"

# ANSI Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

OUTPUT_FILE="uptime_response.csv"
> "$OUTPUT_FILE" # clear the file or create it

# Process devices.sh
while read -r ip hostname user_at os rest; do
    # Skip empty lines
    [ -z "$ip" ] && continue
    
    target="pi@${ip}"
    echo -e "Connecting to ${CYAN}${target}${NC} [${hostname}]..."
    
    # Attempt to run 'uptime -p' command via ssh
    # Using '-n' with ssh is CRITICAL: it prevents ssh from consuming standard input (devices.sh)
    # which otherwise causes the while loop to exit prematurely.
    result=$(sshpass -e ssh -n -o ConnectTimeout=5 -o StrictHostKeyChecking=no "$target" uptime -p 2>/dev/null)
    
    if [ $? -eq 0 ] && [ -n "$result" ]; then
        # Clean up output to prevent CSV breaking (remove commas and newlines)
        clean_result=$(echo "$result" | tr -d '\n' | tr ',' ';')
        echo "$hostname,$clean_result" >> "$OUTPUT_FILE"
        echo -e "Result: ${GREEN}${clean_result}${NC}"
    else
        echo "$hostname,unreachable" >> "$OUTPUT_FILE"
        echo -e "Result: ${RED}unreachable${NC}"
    fi
    echo "----------------------------------------"
done < devices.sh

echo -e "${GREEN}Done. Results saved to $OUTPUT_FILE${NC}"

