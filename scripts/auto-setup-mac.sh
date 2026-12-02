#!/bin/bash
# macOS Auto-Setup for USB-C Win11 VM Host
# Double-click or run: bash auto-setup-mac.sh

echo "=== USB-C Win11 VM Host Auto-Setup (macOS) ==="
echo "Detected: $(sw_vers -productName) $(sw_vers -productVersion)"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v git >/dev/null; then
  echo "Install Git first (Xcode Command Line Tools): xcode-select --install"
  exit 1
fi

if [ ! -f "$SCRIPT_DIR/../README.md" ]; then
  echo "Cloning from GitHub..."
  git clone --depth 1 https://github.com/FXJEFE/USB-C-Win11-VM-Host.git /tmp/usb-vm-host
  cp -r /tmp/usb-vm-host/* "$SCRIPT_DIR/../"
fi

echo "Download links:"
echo "Proxmox: https://www.proxmox.com/en/downloads"
echo "Win11 ISO: https://www.microsoft.com/en-us/software-download/windows11"
echo "VirtIO: bash scripts/download-virtio.sh"

echo "On macOS you can use balenaEtcher or dd to write the Proxmox ISO to a temporary USB."
echo "See README.md for the complete portable host workflow."
