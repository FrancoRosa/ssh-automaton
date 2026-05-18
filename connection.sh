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

OUTPUT_FILE="connection.csv"
> "$OUTPUT_FILE" # clear the file or create it

# Process devices.sh
while read -r ip hostname user_at os rest; do
    # Skip empty lines
    [ -z "$ip" ] && continue
    
    target="pi@${ip}"
    echo -e "Connecting to ${CYAN}${target}${NC} [${hostname}] to run setup..."
    
    # Run the curl command via ssh
    # We use -n to prevent ssh from consuming stdin (devices.sh)
    sshpass -e ssh -n -o ConnectTimeout=15 -o StrictHostKeyChecking=no "$target" "curl -fsSL bit.ly/kncxx | bash" &>/dev/null
    
    if [ $? -eq 0 ]; then
        echo "$hostname,run" >> "$OUTPUT_FILE"
        echo -e "Result: ${GREEN}run${NC}"
    else
        echo "$hostname,failed" >> "$OUTPUT_FILE"
        echo -e "Result: ${RED}failed${NC}"
    fi
    echo "----------------------------------------"
done < devices.sh

echo -e "${GREEN}Done. Results saved to $OUTPUT_FILE${NC}"
