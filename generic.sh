#!/bin/bash

# Ensure sshpass is available
if ! command -v sshpass &> /dev/null
then
    echo "sshpass could not be found, please install it (e.g., sudo apt install sshpass)."
    exit 1
fi

# Check argument
if [ $# -lt 1 ]; then
    echo "Usage: $0 <command>"
    echo "Example: $0 sudo pm2 flush"
    exit 1
fi

# Combine all arguments into the command to run
CMD="$*"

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
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

OUTPUT_FILE="result.csv"
> "$OUTPUT_FILE" # clear the file or create it

# Process devices.sh
while read -r ip hostname user_at os rest; do
    # Skip empty lines
    [ -z "$ip" ] && continue
    
    target="pi@${ip}"
    echo -e "Connecting to ${CYAN}${target}${NC} [${hostname}]..."
    echo -e "Running command: ${YELLOW}${CMD}${NC}"
    
    # Run the command via ssh (capturing both stdout and stderr)
    # Using '-n' with ssh is CRITICAL: it prevents ssh from consuming standard input (devices.sh)
    result=$(sshpass -e ssh -n -o ConnectTimeout=15 -o StrictHostKeyChecking=no "$target" "$CMD" 2>&1)
    exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        echo "$hostname,run" >> "$OUTPUT_FILE"
        echo -e "Status: ${GREEN}run${NC}"
        if [ -n "$result" ]; then
            echo -e "Output:\n${GREEN}${result}${NC}"
        else
            echo -e "Output: (no output)"
        fi
    else
        echo "$hostname,failed" >> "$OUTPUT_FILE"
        echo -e "Status: ${RED}failed${NC} (Exit Code: $exit_code)"
        if [ -n "$result" ]; then
            echo -e "Error Output:\n${RED}${result}${NC}"
        fi
    fi
    echo "----------------------------------------"
done < devices.sh

echo -e "${GREEN}Done. Results saved to $OUTPUT_FILE${NC}"
