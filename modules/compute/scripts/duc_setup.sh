#!/bin/bash

# No-IP DUC setup script for Oracle/Ubuntu
# This script will install the latest No-IP DUC, then prompt for your No-IP credentials and hostname, and set up the systemd service.

# --- Install No-IP DUC ---
echo "Downloading latest No-IP DUC..."
cd /tmp || exit 1
wget --content-disposition https://www.noip.com/download/linux/latest
TARBALL=$(ls noip-duc_*.tar.gz | head -n1)
if [ -z "$TARBALL" ]; then
    echo "Failed to download No-IP DUC tarball."
    exit 1
fi
tar xf "$TARBALL"
cd noip-duc_*/binaries || exit 1
if [ -f ./noip-duc_*_amd64.deb ]; then
    sudo apt install -y ./noip-duc_*_amd64.deb
else
    echo "No amd64 .deb found. Please install manually for your architecture."
    exit 1
fi
cd ~

read -p "Enter your No-IP username: " NOIP_USER
read -s -p "Enter your No-IP password: " NOIP_PASS
echo

# Find the noip-duc binary
NOIP_BIN=$(command -v noip-duc)
if [ -z "$NOIP_BIN" ]; then
    echo "noip-duc binary not found. Please install the No-IP DUC first."
    exit 1
fi

# Create the systemd service file
SERVICE_FILE="/etc/systemd/system/noip-duc.service"
sudo bash -c "cat > $SERVICE_FILE" <<EOF
[Unit]
Description=No-IP Dynamic Update Client (DUC)
After=network.target

[Service]
Type=simple
ExecStart=$NOIP_BIN -u $${NOIP_USER} -p $${NOIP_PASS} -g ${NOIP_HOST}
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd and enable/start the service
sudo systemctl daemon-reload
sudo systemctl enable noip-duc
sudo systemctl restart noip-duc
sudo systemctl status noip-duc --no-pager
