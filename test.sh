#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}Choose an option:${NC}"

options=("Start Service" "Restart Service" "Exit")

select opt in "${options[@]}"
do
    case $opt in
        "Start Service")
            echo -e "${GREEN}Starting...${NC}"
            ;;
        "Restart Service")
            echo -e "${RED}Restarting...${NC}"
            ;;
        "Exit")
            break
            ;;
        *)
            echo "Invalid option"
            ;;
    esac
done