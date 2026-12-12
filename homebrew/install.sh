#!/usr/bin/env bash
# Install Homebrew if it is missing.
set -euo pipefail
if [[ -x /opt/homebrew/bin/brew ]]; then
  echo " ✓ Homebrew present"
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
