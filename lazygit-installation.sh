#!/usr/bin/env bash

# This sets the script to exit immediately if a command exits with a non-zero status,
# treat unset variables as an error, and prevents errors in a pipeline from being masked.
set -euo pipefail

WORKDIR=$(mktemp -d)

cleanup() {
    rm -rf "$WORKDIR"
    echo "Cleaned up temporary files."
}
trap cleanup EXIT

echo "Entering secure temporary directory: $WORKDIR"
cd "$WORKDIR"

echo "checking for latest lazygit version..."
LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')

if [ -z "$LAZYGIT_VERSION" ]; then
  echo "Failed to fetch the latest lazygit version."
  exit 1
fi

echo "Found version: ${LAZYGIT_VERSION}"
echo "Downloading lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz..."
curl -Lo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"

echo "Extracting lazygit..."
tar xf lazygit.tar.gz lazygit

echo "Installing to /usr/local/bin (requires sudo)..."
sudo install lazygit /usr/local/bin/

echo "lazygit ${LAZYGIT_VERSION} has been installed successfully!"
lazygit --version