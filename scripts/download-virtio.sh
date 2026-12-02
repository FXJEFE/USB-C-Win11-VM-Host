#!/bin/bash
# Download stable VirtIO drivers ISO
set -e
echo "Downloading stable virtio-win.iso (~837 MB)..."
wget -c -O virtio-win.iso \
  "https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso"
echo "Download complete. Upload this ISO to Proxmox storage (local → ISO Images)."
