# USB-C Portable Host for Windows 11 VM
## Full Setup: Developer Tools + Media + ISO + Drivers + GPU Passthrough + OpenGL+++

This package turns a large **USB-C SSD / NVMe enclosure** into a complete portable hypervisor host running **Proxmox VE**. Plug it into any compatible PC, boot from the USB-C drive, and you get a fully configured **Windows 11 26H2 VM** with:

- Full **GPU passthrough** (near-native performance)
- **OpenGL / DirectX / Vulkan** working at full speed
- All **VirtIO drivers** + QEMU Guest Agent
- Complete **developer toolchain**
- Media production tools
- ISOs, drivers, and configs stored on the same drive

### Hardware Requirements
- USB-C SSD or NVMe in USB4/Thunderbolt enclosure (recommended ≥ 1 TB, preferably 2 TB+)
- Host PC with:
  - CPU supporting IOMMU (Intel VT-d or AMD-Vi) — **must be enabled in BIOS**
  - Discrete GPU (NVIDIA or AMD) for passthrough (iGPU can stay on host)
  - UEFI boot capable of booting from USB-C
- Optional: Second display or headless + RDP/Parsec after driver install

---

## Multi-OS Auto-Setup & Distribution

### Download & Install on a New Device
1. **From GitHub** (recommended):  
   `git clone https://github.com/FXJEFE/USB-C-Win11-VM-Host.git`  
   Or download the ZIP from the repo.

2. **From Mega**: Upload the completed package (or the `.tar.gz` / `.7z`) to your Mega account and share the link. On a new device, download the archive, extract it, and run the matching auto-setup script below.

3. **Via USB**:
   - Copy the entire folder to a USB stick.
   - On the target machine plug in the USB and run:
     - **Windows**: double-click `scripts/auto-setup.bat`
     - **Linux**: `bash scripts/auto-setup.sh`
     - **macOS**: `bash scripts/auto-setup-mac.sh`

The scripts detect the OS, pull the latest files from GitHub if needed, and print the exact next steps (download Proxmox 9.3 ISO, VirtIO, Windows 11 26H2, etc.).

### Creating a .7z Archive
On any machine with 7-Zip:
```bash
7z a -mx=9 USB-C-Win11-VM-Host.7z USB-C-Win11-VM-Host/
```
Upload the `.7z` to Mega for easy distribution.

### Current Official Proxmox
- **Proxmox VE 9.3-1** (released 25 Nov 2026)  
  Download: https://www.proxmox.com/en/downloads  
  SHA256: `cc4fc97b9ac3a5712ad5b665195753571923a18e11f5c2ebb113fdc29a50bd36`

---

## Quick Start Overview

1. Download Proxmox VE ISO and install it **directly onto your USB-C SSD**.
2. Download Windows 11 26H2 ISO + VirtIO ISO onto the USB-C drive.
3. Configure IOMMU + VFIO on the Proxmox host.
4. Create the Windows 11 VM with recommended settings.
5. Install Windows + VirtIO drivers → GPU drivers → developer/media tools.
6. Boot the USB-C drive on any compatible machine.

---

## 1. Downloads

### Official Links (as of Dec 2026)

| Item | Link | Notes |
|------|------|-------|
| **Proxmox VE ISO** | https://www.proxmox.com/en/downloads | Latest 9.3 |
| **Windows 11 26H2 ISO** | https://www.microsoft.com/en-us/software-download/windows11 | Select multi-edition x64 ISO |
| **VirtIO Drivers ISO** | https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso | Stable (~837 MB) |
| **VirtIO Guest Tools** | https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win-guest-tools.exe | Post-install convenience |

**Script to download VirtIO (run on any Linux/macOS):**
```bash
wget -O virtio-win.iso https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso
```

---

## 2. Install Proxmox on the USB-C Drive

1. Write Proxmox ISO to a temporary USB stick (Rufus → DD mode).
2. Boot the target machine from the temporary USB.
3. In the installer, select your **USB-C SSD** as the target disk.
4. Choose **ext4** (or ZFS if you know what you’re doing — avoid on USB for write endurance).
5. Set a strong root password and email.
6. Finish installation and reboot from the USB-C drive.

> Tip: Name the machine something like `usb-vmhost` so you always know you’re on the portable system.

---

## 3. Host Configuration – IOMMU + VFIO

After first boot of Proxmox from USB-C:

```bash
# Enable IOMMU (Intel example — change to amd_iommu=on for AMD)
nano /etc/default/grub
# Add to GRUB_CMDLINE_LINUX_DEFAULT:
# quiet intel_iommu=on iommu=pt

update-grub
# OR if using systemd-boot: edit /etc/kernel/cmdline and run proxmox-boot-tool refresh

# Load VFIO modules
echo -e "vfio\nvfio_iommu_type1\nvfio_pci" >> /etc/modules
update-initramfs -u -k all
reboot
```

Find your GPU:
```bash
lspci -nnk | grep -A3 -E "VGA|3D|Audio"
# Note the IDs e.g. 10de:xxxx
```

Bind to VFIO (replace with your IDs):
```bash
echo "options vfio-pci ids=10de:1e81,10de:10f8" > /etc/modprobe.d/vfio.conf
# Blacklist host drivers if needed
echo "blacklist nouveau" >> /etc/modprobe.d/blacklist.conf
update-initramfs -u -k all
reboot
```

Verify:
```bash
lspci -nnk -s <gpu-address>   # should show vfio-pci
```

---

## 4. Create the Windows 11 VM

Recommended settings (GUI or CLI):

- **OS**: Microsoft Windows 11/2022/2025
- **BIOS**: OVMF (UEFI)
- **Machine**: q35
- **TPM**: Add TPM 2.0 device (required for Win11)
- **CPU**: host (or host,hidden=1 for NVIDIA Code 43 avoidance)
- **Cores**: 6–12 depending on host
- **RAM**: 16–32 GB (ballooning **disabled**)
- **Disk**: VirtIO SCSI, 120–200+ GB, discard=on, iothread=1
- **Network**: VirtIO
- **CDROM 1**: Windows 11 ISO
- **CDROM 2**: VirtIO ISO
- **Display**: Default (remove later if using Primary GPU)
- **QEMU Guest Agent**: Enabled

### CLI example (adjust IDs and sizes):
```bash
qm create 110 --name win11-dev --memory 16384 --cores 8 --sockets 1 \
  --cpu host --machine q35 --bios ovmf --ostype win11 \
  --scsihw virtio-scsi-single --agent enabled=1 \
  --net0 virtio,bridge=vmbr0 \
  --ide2 local:iso/Win11_26H2.iso,media=cdrom \
  --ide0 local:iso/virtio-win.iso,media=cdrom \
  --boot order=scsi0;ide2
# Then add disk, EFI, TPM via GUI or qm set
```

**NVIDIA-specific (to avoid Code 43):**
```bash
# In /etc/pve/qemu-server/110.conf add:
args: -cpu host,kvm=off,hv_vendor_id=GenuineIntel
# or cpu: host,hidden=1
```

### Add GPU Passthrough
1. Shut down VM.
2. Hardware → Add → PCI Device → select GPU.
3. Check: **All Functions**, **PCI-Express**, **ROM-Bar**.
4. **Primary GPU** = Yes only if you want the monitor connected to the GPU as the main display.
5. Start VM.

---

## 5. Install Windows 11

1. Boot VM, open noVNC console.
2. At disk selection → Load driver → browse VirtIO CD → `vioscsi\w11\amd64` → Red Hat VirtIO SCSI.
3. Also load NetKVM and Balloon if desired.
4. Install Windows.
5. After first boot, install from VirtIO CD:
   - `virtio-win-gt-x64.msi` (or guest-tools.exe)
   - QEMU Guest Agent
6. Reboot.
7. Install official GPU drivers from NVIDIA/AMD website inside the guest.
8. Enable Remote Desktop or install Parsec / Sunshine for remote access (recommended once Primary GPU is set).

---

## 6. Developer Tools + Media + OpenGL Verification

Inside the Windows 11 VM (run as Administrator), use the included `setup-dev-tools.ps1` or run winget manually.

**Core Developer Stack:**
- Visual Studio Code
- Git + Git LFS
- Python 3.12+
- Node.js LTS
- Docker Desktop
- Visual Studio Community 2022/2025
- Windows Terminal
- PowerShell 7
- WSL2 (Ubuntu)
- CMake, Ninja, vcpkg (optional)

**Media Tools:**
- OBS Studio
- VLC
- HandBrake
- FFmpeg (via winget or chocolatey)
- Audacity
- DaVinci Resolve (manual download)

**OpenGL / Graphics Verification:**
- GPU-Z
- FurMark / Superposition
- OpenGL Extensions Viewer
- `glxgears` via WSL or native test apps

After GPU drivers are installed you should see full OpenGL 4.x / DirectX 12 / Vulkan support.

---

## 7. Portable Use

1. Shut down the VM cleanly.
2. Shut down Proxmox.
3. Unplug the USB-C drive.
4. Plug into another compatible machine.
5. Boot from USB-C.
6. Start the Windows 11 VM.
7. GPU passthrough will work as long as the new host has a compatible GPU in a clean IOMMU group and IOMMU enabled.

---

## Files in this Package

- `README.md` — this guide
- `scripts/download-virtio.sh`
- `scripts/setup-iommu-vfio.sh` (template — edit GPU IDs)
- `scripts/setup-dev-tools.ps1` — run inside Windows guest
- `scripts/auto-setup.sh` — Linux auto-setup
- `scripts/auto-setup.bat` — Windows auto-setup
- `scripts/auto-setup-mac.sh` — macOS auto-setup
- `configs/example-vm-110.conf` — reference VM config

**Important Notes**
- USB-C SSDs have limited write endurance — prefer larger drives and avoid heavy swap.
- Always shut down VMs cleanly before unplugging.
- NVIDIA Code 43 is solved with the `kvm=off` / hidden vendor ID args.
- For best OpenGL performance, use the passed-through GPU as Primary and connect a monitor, or use a high-quality remote solution (Parsec, Moonlight).

Enjoy your portable full-power Windows 11 developer + media workstation!
