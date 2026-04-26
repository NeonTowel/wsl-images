#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Add password to root user
echo -e "password\npassword" | passwd root

# Create user and add to sudo group
useradd -m $USER_NAME
echo -e "$USER_NAME\n$USER_NAME" | passwd $USER_NAME
sudo usermod -aG wheel $USER_NAME
echo "$USER_NAME ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/$USER_NAME
sudo chmod 440 /etc/sudoers.d/$USER_NAME
sudo tee -a /etc/wsl.conf << EOF
[boot]
systemd=true
[user]
default=$USER_NAME
[automount]
enabled=true
[interop]
enabled=true
appendWindowsPath=false
EOF

chown -R $USER_NAME:$USER_NAME /home/$USER_NAME

echo "User configuration completed successfully."
exit 0
