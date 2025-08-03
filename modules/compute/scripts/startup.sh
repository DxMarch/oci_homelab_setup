#! /bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

# ================= Docker Install =================
# Add Docker's official GPG key:
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc

# Ensure the key is readable by apt
chmod a+r /etc/apt/keyrings/docker.asc

# Add the Docker repository to Apt sources:
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" > /etc/apt/sources.list.d/docker.list

# Update apt and install Docker Engine, CLI, containerd, and Docker Compose plugin
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add the default 'ubuntu' user to the 'docker' group (so you don't need sudo for docker commands)
usermod -aG docker ubuntu

# Ensure Docker service starts on boot
systemctl enable docker
systemctl start docker

# ================= Get Homelab from GitHub =================
REPO_URL="https://github.com/DxMarch/homelab.git"
REPO_PATH="/srv/homelab"

echo "Cloning GitHub repository: $REPO_URL to $REPO_PATH..."
git clone "$REPO_URL" "$REPO_PATH" || { echo "Failed to clone repository. Exiting."; exit 1; }

# Change ownership of the cloned directory to your ubuntu user
echo "Setting ownership for $REPO_PATH to ubuntu:ubuntu..."
chown -R ubuntu:ubuntu "$REPO_PATH"

# Navigate to the cloned repo's root
echo "Navigating to $REPO_PATH..."
cd "$REPO_PATH" || { echo "Failed to change directory to $REPO_PATH. Exiting."; exit 1; }

# ================= Placeholder replacement =================
echo "Performing placeholder replacements..."

# Replace email in Traefik's docker-compose.yml
sed -i "s|__LE_EMAIL__|${letsencrypt_email}|g" ./traefik/compose.yml

# Replace domain in Headscale's docker compose
sed -i "s|__HEADSCALE_URL__|${headscale_url}|g" ./headscale/compose.yml

# Replace domain in Headscale's config
sed -i "s|__DO__HEADSCALE_URL__MAIN__|${headscale_url}|g" ./headscale/config.yaml


# ================= Start Docker Compose Stacks =================
echo "Starting Docker Compose stacks..."

# Start Traefik (ensure it's up and network is created first)
echo "Starting Traefik stack..."
docker compose -f ./traefik/compose.yml up -d || { echo "Failed to start Traefik. Exiting."; exit 1; }
echo "Traefik stack started."

# Start Headscale
echo "Starting Headscale stack..."
docker compose -f ./headscale/compose.yml up -d || { echo "Failed to start Headscale. Exiting."; exit 1; }
echo "Headscale stack started."

echo "Homelab setup script completed successfully!"
