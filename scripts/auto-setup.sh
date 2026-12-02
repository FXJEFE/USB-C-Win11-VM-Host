#!/bin/bash
# Multi-OS USB Auto-Setup Helper
# Detects OS and prepares the portable Proxmox + Win11 VM environment
# Run this from the USB drive on a new device (Linux or macOS)

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "=== USB-C Win11 VM Host Auto-Setup ==="
echo "Detected OS: $(uname -s)"

# Download latest scripts if missing
if [ ! -f "$SCRIPT_DIR/../README.md" ]; then
  echo "Cloning project from GitHub..."
  git clone --depth 1 https://github.com/FXJEFE/USB-C-Win11-VM-Host.git /tmp/usb-vm-host || true
  cp -r /tmp/usb-vm-host/* "$SCRIPT_DIR/../" 2>/dev/null || true
fi

echo "1. Download Proxmox VE 9.3 ISO if not present"
if [ ! -f "$SCRIPT_DIR/../isos/proxmox-ve_9.3-1.iso" ]; then
  mkdir -p "$SCRIPT_DIR/../isos"
  echo "Please download manually from: https://www.proxmox.com/en/downloads"
  echo "Or use the mirror: https://mirrors.tuna.tsinghua.edu.cn/proxmox/iso/proxmox-ve_9.3-1.iso"
fi

echo "2. Download VirtIO ISO"
bash "$SCRIPT_DIR/download-virtio.sh" || echo "Run download-virtio.sh manually"

echo "3. Next steps:"
echo "   - Write Proxmox ISO to a temporary USB"
echo "   - Boot and install Proxmox onto this USB-C SSD"
echo "   - Copy the scripts/ and configs/ folders onto the installed system"
echo "   - Run setup-iommu-vfio.sh after first boot"
echo
echo "Done. See README.md for full GPU passthrough and guest setup."
