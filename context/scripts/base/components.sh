#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Update packages repositories
sudo dnf update -y

# Install Python 3
echo "Installing python3-pip"
sudo dnf install -y python3-pip

# Install Podman
echo "Installing podman"
sudo dnf -y install podman

# Enable Podman socket
sudo systemctl enable podman.socket
sudo chmod 4755 /usr/sbin/newuidmap                                                             
sudo chmod 4755 /usr/sbin/newgidmap

# Check Podman version
podman --version

echo "All components installed successfully."
exit 0