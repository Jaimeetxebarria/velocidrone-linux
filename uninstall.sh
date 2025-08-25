#!/bin/bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Potential installation directories
INSTALLATION_DIRECTORIES=(
    "$HOME/.local/share/velocidrone"
    "/opt/velocidrone"
    "$PWD/velocidrone"
)

function is_velocidrone_installed() {
    local dir="$1"
    [ -d "$dir" ] && [ -f "$dir/Launcher" ]
}

# Find the installation directory
INSTALLATION_DIR=""
for dir in "${INSTALLATION_DIRECTORIES[@]}"; do
    if is_velocidrone_installed "$dir"; then
        INSTALLATION_DIR="$dir"
        echo -e "${GREEN}Found VelociDrone installation at: $INSTALLATION_DIR${NC}"
        break
    fi
done

if [ -z "$INSTALLATION_DIR" ]; then
    echo -e "${YELLOW}Installation directory not found.${NC}"
    read -p "Do you want to specify a custom directory? (y/N): " choice
    if [[ "$choice" == "y" ]]; then
        read -p "Enter the path to the installation directory: " INSTALLATION_DIR

        if [[ "$INSTALLATION_DIR" == ~* ]]; then
            INSTALLATION_DIR="${HOME}${INSTALLATION_DIR:1}"
        fi
        INSTALLATION_DIR=$(realpath -m "$INSTALLATION_DIR")

        if [ ! -d "$INSTALLATION_DIR" ]; then
            echo -e "${RED}Directory $INSTALLATION_DIR does not exist.${NC}"
            exit 1
        fi

        if ! is_velocidrone_installed "$INSTALLATION_DIR"; then
            echo -e "${RED}No VelociDrone installation found in $INSTALLATION_DIR.${NC}"
            exit 1
        else echo -e "${GREEN}Found VelociDrone installation at: $INSTALLATION_DIR${NC}"
        fi

    else exit 0
    fi
fi


# Prompt for confirmation before uninstalling
echo -en "${YELLOW}Are you sure you want to uninstall VelociDrone from $INSTALLATION_DIR? (y/N): ${NC}" && read confirm
if [[ "$confirm" != "y" ]]; then
    echo -e "${RED}Uninstallation canceled.${NC}"
    exit 0
fi

if [[ "$INSTALLATION_DIR" == "$HOME"* ]]; then
    DESKTOP_FILE="$HOME/.local/share/applications/velocidrone.desktop"
    SUDO=""
else
    DESKTOP_FILE="/usr/share/applications/velocidrone.desktop"
    sudo groupdel velocidrone && echo -e "${BLUE}Group 'velocidrone' removed.${NC}" || echo -e "${YELLOW}Group 'velocidrone' does not exist or could not be removed.${NC}"
    SUDO="sudo"
fi

if [ -f "$DESKTOP_FILE" ]; then
    $SUDO rm -f "$DESKTOP_FILE" && echo -e "${BLUE}Desktop entry removed.${NC}" || { echo -e "${RED}Failed to remove desktop entry.${NC}"; exit 1; }
else
    echo -e "${YELLOW}No desktop entry found at $DESKTOP_FILE.${NC}"
fi

# Remove the installation directory
$SUDO rm -rf "$INSTALLATION_DIR" && echo -e "${BLUE}Installation directory removed.${NC}" || { echo -e "${RED}Failed to remove installation directory.${NC}"; exit 1; }

echo -e "${GREEN}VelociDrone uninstalled successfully!${NC}"