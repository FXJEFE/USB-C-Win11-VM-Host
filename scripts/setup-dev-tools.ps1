# Run this script as Administrator inside the Windows 11 VM
# Installs developer tools + media tools + OpenGL verification helpers

Write-Host "=== Windows 11 Developer + Media Setup ===" -ForegroundColor Cyan

# Enable winget if needed and update
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "Installing winget / App Installer..."
    # Usually already present on 26H2
}

Write-Host "`nInstalling core developer tools..." -ForegroundColor Green
$devPackages = @(
    "Microsoft.VisualStudioCode",
    "Git.Git",
    "GitHub.GitLFS",
    "Python.Python.3.12",
    "OpenJS.NodeJS.LTS",
    "Docker.DockerDesktop",
    "Microsoft.WindowsTerminal",
    "Microsoft.PowerShell",
    "Microsoft.VisualStudio.2022.Community",
    "Kitware.CMake",
    "Ninja-build.Ninja"
)

foreach ($pkg in $devPackages) {
    Write-Host "Installing $pkg ..."
    winget install --id $pkg --exact --accept-package-agreements --accept-source-agreements --silent
}

Write-Host "`nInstalling media tools..." -ForegroundColor Green
$mediaPackages = @(
    "OBSProject.OBSStudio",
    "VideoLAN.VLC",
    "HandBrake.HandBrake",
    "Gyan.FFmpeg",
    "Audacity.Audacity",
    "TechPowerUp.GPU-Z"
)

foreach ($pkg in $mediaPackages) {
    Write-Host "Installing $pkg ..."
    winget install --id $pkg --exact --accept-package-agreements --accept-source-agreements --silent
}

Write-Host "`nEnabling WSL2..." -ForegroundColor Green
wsl --install -d Ubuntu --no-launch

Write-Host "`n=== Setup Complete ===" -ForegroundColor Cyan
Write-Host "Recommended next steps:"
Write-Host "  1. Reboot"
Write-Host "  2. Install NVIDIA/AMD GPU drivers if not already done"
Write-Host "  3. Open GPU-Z or FurMark to verify OpenGL / DirectX"
Write-Host "  4. Install DaVinci Resolve manually from Blackmagic website if needed"
Write-Host "  5. Configure Docker Desktop and WSL2"
