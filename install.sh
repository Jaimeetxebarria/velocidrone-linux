#!/bin/bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 1. Extract zip to installation directory
if [ ! -f "velocidrone.zip" ]; then
    echo -e "${RED}Error: velocidrone.zip not found in the current directory.${NC}"
    echo -e "${YELLOW}Please download the VelociDrone zip file and place it in the directory you are running this script from.${NC}"
    exit 1
fi


echo "Where do you want to install VelociDrone?"
echo "1) Local (~/.local/share/velocidrone)"
echo "2) Global (/opt/velocidrone)"
echo "3) Here ($PWD/velocidrone)"
echo "4) Custom directory"

read -p ">" choice

case "$choice" in
    1)
        INSTALL_DIR="$HOME/.local/share/velocidrone"
        ;;
    2)
        INSTALL_DIR="/opt/velocidrone"
        ;;
    3)
        INSTALL_DIR=$PWD/velocidrone
        ;;
    4)
        read -p "Enter path for installation (e.g ~/games/velocidrone): " INSTALL_DIR
        ;;
    *)
        echo -e "${RED}Invalid choice, exiting.${NC}"
        exit 1
        ;;
esac

# Resolve the path
[[ $INSTALL_DIR == ~* ]] && INSTALL_DIR="${HOME}${INSTALL_DIR:1}"
INSTALL_DIR=$(realpath -m "$INSTALL_DIR")

# Avoid overwriting existing directories without confirmation
if [[ -d "$INSTALL_DIR" ]]; then
    echo -e "${YELLOW}Warning: Directory $INSTALL_DIR already exists. Contents will be overwritten.${NC}"
    read -p "Do you want to continue? (y/N): " confirm
    if [[ "$confirm" != "y" ]]; then
        echo -e "${RED}Installation aborted.${NC}"
        exit 1
    fi
fi

# Create the installation directory if necessary, with appropriate permissions
if [[ "$INSTALL_DIR" == "$HOME"* ]]; then
    mkdir -p "$INSTALL_DIR"
    echo -e "${BLUE}Installing VelociDrone in local directory $INSTALL_DIR${NC}"
    SUDO=""
else
    sudo mkdir -p "$INSTALL_DIR"
    echo -e "${BLUE}Installing VelociDrone in global directory $INSTALL_DIR${NC}"
    SUDO="sudo"
fi

echo -e "${BLUE}Extracting...${NC}"
$SUDO unzip -o velocidrone.zip -d "$INSTALL_DIR" || {
    echo -e "${RED}Error: Failed to extract velocidrone.zip.${NC}"
    exit 1
}

# Set group ownership to the velocidrone group if installed globally
if [[ "$SUDO" ]]; then
    sudo groupadd velocidrone && echo -e "${BLUE}Created group 'velocidrone'.${NC}" || echo -e "${YELLOW}Group 'velocidrone' already exists.${NC}"
    sudo chown -R :"velocidrone" "$INSTALL_DIR" && echo -e "${BLUE}Set group ownership of $INSTALL_DIR to 'velocidrone'.${NC}"
    sudo chmod -R 770 "$INSTALL_DIR" && echo -e "${BLUE}Set directory permissions for 'velocidrone' group.${NC}"
    echo -e "${YELLOW}NOTE: Users need to be part of the 'velocidrone' group to run the simulator.${NC}"

    read -p "Do you want to add the user '$USER' to the 'velocidrone' group now? (y/N): " adduser
    if [[ "$adduser" == "y" ]]; then
        sudo usermod -aG velocidrone "$USER" && echo -e "${BLUE}Added user $USER to the 'velocidrone' group.${NC}" || echo -e "${RED}Failed to add user $USER to the 'velocidrone' group.${NC}"
        echo -e "${YELLOW}You may need to restart for group changes to take effect.${NC}"
    fi
fi
    
# Make sure the Launcher is executable
$SUDO chmod ug+x "$INSTALL_DIR/Launcher" && echo -e "${BLUE}Launcher executable permissions set.${NC}" || {
    echo -e "${RED}Error: Failed to set executable permissions for Launcher.${NC}"
    exit 1
}

# 2. Create the .desktop file for VelociDrone

# Check if it's a local installation
if [[ -z "$SUDO" ]]; then
    DESKTOP_FILE="$HOME/.local/share/applications/velocidrone.desktop"
    mkdir -p "$(dirname "$DESKTOP_FILE")"
    echo -en "${BLUE}Local installation: ${NC}"
else
    DESKTOP_FILE="/usr/share/applications/velocidrone.desktop"
    sudo mkdir -p "$(dirname "$DESKTOP_FILE")"
    echo -en "${BLUE}System-wide installation: ${NC}"
fi


$SUDO tee $DESKTOP_FILE <<EOF > /dev/null
[Desktop Entry]
Name=VelociDrone
Comment=VelociDrone is a realistic and feature-packed FPV simulator for racing, freestyle and combat
Exec=$INSTALL_DIR/Launcher
Icon=$INSTALL_DIR/app/velocidrone_Data/Resources/UnityPlayer.png
Type=Application
Categories=Game;Simulation;
EOF

echo -e "${BLUE}Desktop entry created at $DESKTOP_FILE${NC}"


# 3. Fix CA certificate path for VelociDrone, which expects /etc/ssl/certs/ca-certificates.crt
TARGET_CA_BUNDLE_PATH="/etc/ssl/certs/ca-certificates.crt"

CA_BUNDLE_PATHS=(
  "$TARGET_CA_BUNDLE_PATH"                # Debian / Ubuntu / Arch (already here)
  "/etc/ssl/ca-bundle.pem"                # openSUSE / SLE
  "/etc/pki/tls/certs/ca-bundle.crt"      # Fedora / RHEL / CentOS
)


found=false

for src in "${CA_BUNDLE_PATHS[@]}"; do
    if [ -f "$src" ]; then
        if [ "$src" != "$TARGET_CA_BUNDLE_PATH" ]; then
            echo -e "${BLUE}Found CA bundle at $src${NC}"
            echo -e "${BLUE}Creating symlink: $TARGET_CA_BUNDLE_PATH -> $src${NC}"
            sudo mkdir -p "$(dirname "$TARGET_CA_BUNDLE_PATH")"
            sudo ln -sf "$src" "$TARGET_CA_BUNDLE_PATH"
        else
            echo -e "${BLUE}System already has CA bundle at $TARGET_CA_BUNDLE_PATH, no action needed.${NC}"
        fi

        found=true
        break
    fi
done

if ! $found; then
    echo -e "${RED}Error: No CA certificate bundle found in the expected locations.${NC}"
    echo -e "${YELLOW}Please install the ca-certificates package or create a symlink manually.${NC}"
    exit 1
fi

echo -e "${GREEN}VelociDrone installed successfully! You can now launch it from your applications menu.${NC}"
echo -e "${YELLOW}NOTE: The icon won't appear until you launch the game the first time, as it has to be downloaded.${NC}"