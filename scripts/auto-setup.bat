@echo off
REM Windows Auto-Setup for USB-C Win11 VM Host
REM Run this .bat from the USB drive on a new Windows device

echo === USB-C Win11 VM Host Auto-Setup (Windows) ===
echo Detected OS: Windows

set SCRIPT_DIR=%~dp0
cd /d %SCRIPT_DIR%

echo 1. Checking for Git...
where git >nul 2>nul
if %errorlevel% neq 0 (
  echo Git not found. Install Git from https://git-scm.com/ or download the package from:
  echo https://github.com/FXJEFE/USB-C-Win11-VM-Host
  pause
  exit /b 1
)

echo 2. Cloning/updating project...
if not exist "..\README.md" (
  git clone --depth 1 https://github.com/FXJEFE/USB-C-Win11-VM-Host.git ..\tmp-clone
  xcopy /E /I /Y ..\tmp-clone\* ..\
  rmdir /S /Q ..\tmp-clone
)

echo 3. Download instructions:
echo    - Proxmox VE 9.3: https://www.proxmox.com/en/downloads
echo    - Windows 11 26H2 ISO: https://www.microsoft.com/en-us/software-download/windows11
echo    - VirtIO: run scripts\download-virtio.sh from WSL or Linux

echo 4. Recommended tools to install:
echo    - Rufus (for writing Proxmox ISO)
echo    - 7-Zip (to extract .7z packages if used)

echo.
echo Setup helper finished. Open README.md for the full workflow.
pause
