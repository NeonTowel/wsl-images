#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

if [ "$(whoami)" != "$USER_NAME" ]; then
  echo "This script must be run as $USER_NAME user during container build."
  exit 1
fi

export PATH=/home/$USER_NAME/bin:$PATH

# Install go
omt lang:go:install

# Install rust
omt lang:rust:install
export PATH=/home/$USER_NAME/.cargo/bin:$PATH
rustup component add rust-analyzer

# Install node
omt lang:node:install

echo "Programming language and runtime configuration completed successfully for the $USER_NAME user."

exit 0
