#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

if [ "$(whoami)" != "$USER_NAME" ]; then
  echo "This script must be run as $USER_NAME user during container build."
  exit 1
fi

export PATH=/home/$USER_NAME/bin:$PATH

omt update

# Install tools
echo "Installing 7zip..."
omt tools:7zip:install -v

echo "Installing gum..."
omt tools:gum:install

echo "Installing glow..."
omt tools:glow:install

echo "Installing gomplate..."
omt tools:gomplate:install

echo "Installing fonts..."
omt tools:fonts:install

echo "Installing fzf..."
omt tools:fzf:install

echo "Installing lsd..."
omt tools:lsd:install

echo "Installing bat..."
omt tools:bat:install

echo "Installing starship..."
omt tools:starship:install

echo "Installing az..."
omt tools:az:install

echo "Installing azd..."
omt tools:azd:install

#echo "Installing gcloud..."
#omt tools:gcloud:install

echo "Installing awesome-git..."
omt tools:awesome-git:install

echo "Installing direnv..."
omt tools:direnv:install

echo "Installing openshift..."
omt tools:openshift:install

echo "Installing k8s..."
omt tools:k8s:install

echo "Installing difft..."
omt tools:difft:install

#echo "Cleaning up..."
#source "$HOME/google-cloud-sdk/path.bash.inc"
#rm -rf /home/$USER_NAME/google-cloud-sdk/.install \
#       /home/$USER_NAME/google-cloud-sdk/data/cli \

echo "Tools configuration completed successfully for the $USER_NAME user."

exit 0
