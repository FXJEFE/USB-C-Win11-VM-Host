#!/bin/bash
# Template – edit GPU IDs before running
# Enable IOMMU + VFIO for GPU passthrough on Proxmox

set -e

echo "=== Proxmox IOMMU + VFIO Setup Template ==="
echo "Edit this script with your GPU vendor:device IDs first!"
echo

# Example for NVIDIA – replace with output of: lspci -nn | grep -E "VGA|Audio"
GPU_IDS="10de:1e81,10de:10f8"

# 1. Enable IOMMU (Intel). Change to amd_iommu=on for AMD.
if grep -q "intel_iommu=on" /etc/default/grub; then
  echo "IOMMU already present in GRUB"
else
  sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="/GRUB_CMDLINE_LINUX_DEFAULT="intel_iommu=on iommu=pt /' /etc/default/grub
  update-grub
fi

# 2. VFIO modules
grep -qxF "vfio" /etc/modules || echo "vfio" >> /etc/modules
grep -qxF "vfio_iommu_type1" /etc/modules || echo "vfio_iommu_type1" >> /etc/modules
grep -qxF "vfio_pci" /etc/modules || echo "vfio_pci" >> /etc/modules

# 3. Bind GPU
echo "options vfio-pci ids=${GPU_IDS}" > /etc/modprobe.d/vfio.conf

# 4. Optional blacklist (uncomment if host tries to claim the GPU)
# echo "blacklist nouveau" >> /etc/modprobe.d/blacklist.conf
# echo "blacklist nvidia" >> /etc/modprobe.d/blacklist.conf

update-initramfs -u -k all

echo
echo "Reboot now, then verify with:"
echo "  lspci -nnk | grep -A3 VGA"
echo "Kernel driver in use should be vfio-pci"
