#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

if [ "$(whoami)" != "$USER_NAME" ]; then
  echo "This script must be run as $USER_NAME user during container build."
  exit 1
fi

export PATH=/home/$USER_NAME/bin:$PATH
export FNM_PATH="$HOME/.local/share/fnm"
export PATH=$FNM_PATH:$PATH
eval "$(fnm env --shell bash)"
omt update

# Install apps

echo "Installing claude..."
omt apps:claude:install UNATTENDED=true

echo "Installing codex..."
omt apps:codex:install UNATTENDED=true

echo "Installing gemini..."
omt apps:gemini:install UNATTENDED=true

echo "Installing opencode..."
omt apps:opencode:install UNATTENDED=true

echo "Installing mods..."
omt apps:mods:install UNATTENDED=true

echo "Installing crush..."
omt apps:crush:install UNATTENDED=true

echo "Cleaning up..."
# 1. Clean npm cache and temp files
npm cache clean --force && \
rm -rf /tmp/npm-* ~/.npm && \
# 2. Clean fnm multishell caches and downloads
rm -rf ~/.local/share/fnm/downloads \
        ~/.local/share/fnm/aliases \
        ~/.cache/fnm_multishells && \
# 3. Trim fat from the globally installed Gemini package
find $(fnm env --use-on-cd | grep -o 'FNM_MULTISHELL_PATH=[^ ]*' | cut -d= -f2)/lib/node_modules \
    -name "*.md" -delete -o \
    -name "*.map" -delete -o \
    -name "LICENSE*" -delete -o \
    -name "test" -type d -exec rm -rf {} + -o \
    -name ".cache" -type d -exec rm -rf {} + 2>/dev/null || true

echo "Apps configuration completed successfully for the $USER_NAME user."

exit 0
