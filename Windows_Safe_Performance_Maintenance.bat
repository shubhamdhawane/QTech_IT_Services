@echo off
setlocal EnableExtensions
title Windows 10/11 Safe Performance Maintenance
color 0A

:: Safe maintenance utility. Does not disable services, alter startup apps,
:: delete Downloads/Documents, empty Recycle Bin, clear browser profiles,
:: or change VMware/Hyper-V settings.

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

:MENU
cls
echo ==========================================================
echo       WINDOWS 10/11 - SAFE PERFORMANCE MAINTENANCE
echo ==========================================================
echo This script uses conservative maintenance actions only.
echo It will NOT disable services or remove personal files.
echo.
echo [1] View system and disk information
echo [2] Clean temporary files (user and Windows temp only)
echo [3] Flush DNS cache
echo [4] Run Windows system file check (SFC)
echo [5] Run DISM component-store health check
echo [6] Open Windows Storage settings
echo [7] Open Task Manager
echo [8] Open VMware-related services (view only)
echo [9] Exit
echo.
choice /c 123456789 /n /m "Select an option (1-9): "
if errorlevel 9 goto END
if errorlevel 8 goto VMWARE
if errorlevel 7 goto TASKMGR
if errorlevel 6 goto STORAGE
if errorlevel 5 goto DISM
if errorlevel 4 goto SFC
if errorlevel 3 goto DNS
if errorlevel 2 goto CLEAN
if errorlevel 1 goto INFO

:INFO
cls
echo ==== SYSTEM INFORMATION ====
systeminfo | findstr /B /C:"OS Name" /C:"OS Version" /C:"System Type" /C:"Total Physical Memory"
echo.
echo ==== LOGICAL DISKS ====
wmic logicaldisk get caption,freespace,size 2>nul
if errorlevel 1 powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID,@{N='FreeGB';E={[math]::Round($_.FreeSpace/1GB,2)}},@{N='SizeGB';E={[math]::Round($_.Size/1GB,2)}} | Format-Table -AutoSize"
echo.
echo ==== MEMORY ====
powershell -NoProfile -Command "Get-CimInstance Win32_OperatingSystem | Select-Object @{N='TotalRAM_GB';E={[math]::Round($_.TotalVisibleMemorySize/1MB,2)}},@{N='FreeRAM_GB';E={[math]::Round($_.FreePhysicalMemory/1MB,2)}} | Format-List"
echo.
pause
goto MENU

:CLEAN
cls
echo ==== TEMPORARY FILE CLEANUP ====
echo Only files and folders inside these locations are targeted:
echo   1. %TEMP%
echo   2. %WINDIR%\Temp
echo.
echo Personal folders, Downloads, browser data, Recycle Bin,
echo VMware files and virtual-machine disks are NOT touched.
echo Apps may have temporary files in use; those will be skipped.
echo.
choice /c YN /n /m "Continue with temp cleanup? (Y/N): "
if errorlevel 2 goto MENU
echo.
echo Cleaning current user's temp folder...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=$env:TEMP; if(Test-Path -LiteralPath $p){Get-ChildItem -LiteralPath $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue; Write-Host 'User temp cleanup attempted.'} else {Write-Host 'User temp folder not found.'}"
echo.
echo Cleaning Windows temp folder...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=Join-Path $env:WINDIR 'Temp'; if(Test-Path -LiteralPath $p){Get-ChildItem -LiteralPath $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue; Write-Host 'Windows temp cleanup attempted.'} else {Write-Host 'Windows temp folder not found.'}"
echo.
echo Finished. Files in use or protected by Windows may remain.
pause
goto MENU

:DNS
cls
echo ==== DNS CACHE ====
ipconfig /flushdns
echo.
pause
goto MENU

:SFC
cls
echo ==== SYSTEM FILE CHECKER ====
echo This can take some time. Do not close this window.
sfc /scannow
echo.
echo Review the final SFC message above.
pause
goto MENU

:DISM
cls
echo ==== DISM COMPONENT STORE HEALTH CHECK ====
echo This can take some time and may use Windows Update.
DISM /Online /Cleanup-Image /ScanHealth
echo.
echo Scan completed. This option scans only; it does not repair.
echo If corruption is reported, use DISM /Online /Cleanup-Image /RestoreHealth
echo under IT guidance, then run sfc /scannow.
pause
goto MENU

:STORAGE
start ms-settings:storagesense
goto MENU

:TASKMGR
start taskmgr
goto MENU

:VMWARE
cls
echo ==== VMWARE SERVICES (VIEW ONLY) ====
echo No VMware services will be stopped or changed.
sc query type= service state= all | findstr /I "VMware"
echo.
echo Review the services above. Keep required VMware services running
echo while your virtual machines are in use.
pause
goto MENU

:END
echo.
echo Maintenance utility closed. Restart Windows only if required
echo by a repair operation or Windows Update.
endlocal
exit /b 0
