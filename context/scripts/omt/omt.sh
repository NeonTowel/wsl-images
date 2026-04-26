#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

if [ "$(whoami)" != "$USER_NAME" ]; then
  echo "This script must be run as $USER_NAME user during container build."
  exit 1
fi

# Add oh my taskfiles and install tools
sh -c "$(curl --location https://raw.githubusercontent.com/NeonTowel/oh-my-taskfiles/refs/heads/main/install.sh)"

tee -a /home/$USER_NAME/.bashrc << 'EOF'

# Custom environment variables and aliases
alias omt='task -d $HOME/.omt'
export PATH=$HOME/bin:$PATH
EOF

# Setup omt alias and path for build
omt() {
  task -d "/home/$USER_NAME/.omt" "$@"
}
export PATH=/home/$USER_NAME/bin:$PATH

task --version

# Install omt binary release, that supersedes the shell alias
task -d "/home/$USER_NAME/.omt" tools:omt:install

omt changelog

export CHSH=no
export RUNZSH=no
omt tools:zsh:setup

echo "Oh My Taskfiles configuration completed successfully for the $USER_NAME user."

exit 0
