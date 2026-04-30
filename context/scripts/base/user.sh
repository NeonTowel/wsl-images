#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Add password to root user
echo -e "password\npassword" | passwd root

# Create user and add to sudo group
useradd -m $USER_NAME
echo -e "$USER_NAME\n$USER_NAME" | passwd $USER_NAME
usermod -aG wheel $USER_NAME

echo "$USER_NAME ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/$USER_NAME
chmod 440 /etc/sudoers.d/$USER_NAME

cat << EOF > /etc/wsl.conf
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

cat << EOF > /etc/systemd/system/wsl-root-optimize.service
[Unit]
Description=Optimize WSL2 Ext4 Root Mount
DefaultDependencies=no
After=local-fs.target

[Service]
Type=oneshot
# Remount the root filesystem with our optimized IO parameters
ExecStart=/bin/mount -o remount,rw,noatime,nodiratime,commit=60,discard,errors=remount-ro,data=ordered /dev/sdd /

[Install]
WantedBy=multi-user.target
EOF

systemctl enable wsl-root-optimize.service

cat << EOF >> /etc/sysctl.d/99-wsl-performance.conf
# --- Memory & Swap ---
vm.swappiness=40
vm.vfs_cache_pressure=50

# --- File I/O Optimization ---
vm.dirty_background_ratio=3
vm.dirty_ratio=10

# --- Filesystem Watchers ---
fs.inotify.max_user_watches=524288
fs.inotify.max_user_instances=8192

# --- Network Optimization ---
net.ipv4.tcp_tw_reuse=1
net.core.somaxconn=65535

# Increase ephemeral port range to prevent port exhaustion during heavy concurrent network pulls (Docker, NPM, Cargo)
net.ipv4.ip_local_port_range=1024 65535
# Expand read/write buffers for the Mirrored Network hypervisor bridge.
net.core.rmem_max=2500000
net.core.wmem_max=2500000
EOF

sudo tee /etc/systemd/journald.conf.d/wsl-limit.conf << EOF
[Journal]
SystemMaxUse=100M
RuntimeMaxUse=50M
EOF

systemctl enable podman.socket
chmod 4755 /usr/sbin/newuidmap
chmod 4755 /usr/sbin/newgidmap

chown -R $USER_NAME:$USER_NAME /home/$USER_NAME

echo "User configuration completed successfully."
exit 0
