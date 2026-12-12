@echo off
setlocal EnableExtensions
title Windows Maintenance and Troubleshooting Toolkit
color 0B

:: Windows 10/11 support toolkit.
:: Creates a log on the current user's Desktop.
:: Does not delete personal folders, browser profiles, app data, or VMware files.
:: Some repair options modify Windows networking/system components and require approval.

set "LOG=%USERPROFILE%\Desktop\PC_Maintenance_Log.txt"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo Please right-click this file and select "Run as administrator".
    pause
    exit /b 1
)

echo Windows Maintenance and Troubleshooting Toolkit > "%LOG%"
echo Started: %DATE% %TIME% >> "%LOG%"
echo Computer: %COMPUTERNAME% >> "%LOG%"
echo User: %USERNAME% >> "%LOG%"
echo. >> "%LOG%"

:MENU
cls
echo ==========================================================
echo       WINDOWS 10/11 MAINTENANCE & TROUBLESHOOTING
echo ==========================================================
echo Log file: %LOG%
echo.
echo DIAGNOSTICS
echo [1] Create system health report
echo [2] Network diagnostics (IP, DNS, ping, route, proxy)
echo [3] Check disk file-system status (online scan)
echo [4] View running services and startup apps
echo.
echo SAFE MAINTENANCE
echo [5] Clean Windows and user temporary folders
echo [6] Flush DNS cache
echo [7] Clear Microsoft Store cache (wsreset)
echo [8] Open Windows Update settings
echo [9] Open Installed Apps repair/uninstall settings
echo.
echo WINDOWS REPAIR
echo [10] Run DISM RestoreHealth
echo [11] Run System File Checker (SFC)
echo [12] Reset Winsock (may require restart)
echo.
echo SUPPORT TOOLS
echo [13] Open Task Manager
echo [14] Open Reliability Monitor
echo [15] View VMware services (read-only)
echo [16] Exit
echo.
choice /c 123456789abcdef /n /m "Choose an option: "
if errorlevel 16 goto END
if errorlevel 15 goto VMWARE
if errorlevel 14 goto RELIABILITY
if errorlevel 13 goto TASKMGR
if errorlevel 12 goto WINSOCK
if errorlevel 11 goto SFC
if errorlevel 10 goto DISM
if errorlevel 9 goto APPS
if errorlevel 8 goto UPDATE
if errorlevel 7 goto STORE
if errorlevel 6 goto DNS
if errorlevel 5 goto CLEAN
if errorlevel 4 goto SERVICES
if errorlevel 3 goto DISK
if errorlevel 2 goto NETWORK
if errorlevel 1 goto REPORT

:REPORT
cls
echo Creating system health report...
(
echo ==== COMPUTER / WINDOWS ====
systeminfo
echo.
echo ==== DISK SPACE ====
powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select DeviceID,@{N='FreeGB';E={[math]::Round($_.FreeSpace/1GB,2)}},@{N='SizeGB';E={[math]::Round($_.Size/1GB,2)}} | Format-Table -AutoSize"
echo.
echo ==== MEMORY ====
powershell -NoProfile -Command "Get-CimInstance Win32_OperatingSystem | Select @{N='TotalRAM_GB';E={[math]::Round($_.TotalVisibleMemorySize/1MB,2)}},@{N='FreeRAM_GB';E={[math]::Round($_.FreePhysicalMemory/1MB,2)}} | Format-List"
echo.
echo ==== CPU LOAD ====
powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select Name,LoadPercentage | Format-Table -AutoSize"
echo.
echo ==== WINDOWS ACTIVATION ====
cscript //nologo %WINDIR%\System32\slmgr.vbs /xpr
) >> "%LOG%" 2>&1
echo Report saved to Desktop\PC_Maintenance_Log.txt
pause
goto MENU

:NETWORK
cls
echo Running network diagnostics...
(
echo ==== NETWORK DIAGNOSTICS %DATE% %TIME% ====
ipconfig /all
echo.
echo ==== DNS LOOKUP ====
nslookup microsoft.com
echo.
echo ==== INTERNET PING ====
ping 1.1.1.1 -n 4
echo.
echo ==== DNS PING ====
ping microsoft.com -n 4
echo.
echo ==== ROUTE ====
tracert -d -h 12 -w 700 1.1.1.1
echo.
echo ==== WINHTTP PROXY ====
netsh winhttp show proxy
echo.
echo ==== HTTPS TEST ====
powershell -NoProfile -Command "Test-NetConnection www.microsoft.com -Port 443"
) >> "%LOG%" 2>&1
echo Network results appended to Desktop\PC_Maintenance_Log.txt
notepad "%LOG%"
pause
goto MENU

:DISK
cls
echo This runs an online NTFS scan on drive C:.
echo It does not schedule an offline repair or force a reboot.
choice /c YN /n /m "Run chkdsk C: /scan now? (Y/N): "
if errorlevel 2 goto MENU
chkdsk C: /scan >> "%LOG%" 2>&1
echo Disk scan finished. Review the output in the log.
pause
goto MENU

:SERVICES
cls
echo Saving running services and startup application list...
(
echo ==== RUNNING SERVICES ====
powershell -NoProfile -Command "Get-Service | Where-Object Status -eq 'Running' | Sort-Object DisplayName | Format-Table Status,Name,DisplayName -AutoSize"
echo.
echo ==== STARTUP APPS ====
powershell -NoProfile -Command "Get-CimInstance Win32_StartupCommand | Select Name,Location,Command | Format-List"
) >> "%LOG%" 2>&1
echo Results appended to Desktop\PC_Maintenance_Log.txt
notepad "%LOG%"
pause
goto MENU

:CLEAN
cls
echo This removes contents only from:
echo   %TEMP%
echo   %WINDIR%\Temp
echo.
echo It does NOT clean Downloads, Desktop, Documents, browser profiles,
echo Recycle Bin, application settings, VMware files or VM disks.
choice /c YN /n /m "Continue with temporary-file cleanup? (Y/N): "
if errorlevel 2 goto MENU
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; $paths=@($env:TEMP,(Join-Path $env:WINDIR 'Temp')); foreach($p in $paths){if(Test-Path -LiteralPath $p){Get-ChildItem -LiteralPath $p -Force | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue}}; 'Temporary cleanup attempted. Files in use may remain.' | Tee-Object -FilePath $env:USERPROFILE\Desktop\PC_Maintenance_Log.txt -Append"
pause
goto MENU

:DNS
cls
ipconfig /flushdns
echo DNS cache flush result: %ERRORLEVEL% >> "%LOG%"
pause
goto MENU

:STORE
cls
echo This launches Microsoft's Store cache reset utility.
echo It does not uninstall Store apps or delete personal documents.
start "" wsreset.exe
echo wsreset launched. >> "%LOG%"
pause
goto MENU

:UPDATE
start ms-settings:windowsupdate
goto MENU

:APPS
start ms-settings:appsfeatures
goto MENU

:DISM
cls
echo DISM RestoreHealth checks and repairs the Windows component store.
echo It may contact Windows Update and can take a while.
echo Do not power off the PC during the operation.
choice /c YN /n /m "Run DISM RestoreHealth? (Y/N): "
if errorlevel 2 goto MENU
DISM /Online /Cleanup-Image /RestoreHealth >> "%LOG%" 2>&1
echo DISM completed with exit code %ERRORLEVEL% >> "%LOG%"
echo DISM finished. Review the log, then run SFC if appropriate.
pause
goto MENU

:SFC
cls
echo SFC scans and repairs protected Windows system files.
echo It may take several minutes.
choice /c YN /n /m "Run sfc /scannow? (Y/N): "
if errorlevel 2 goto MENU
sfc /scannow >> "%LOG%" 2>&1
echo SFC completed with exit code %ERRORLEVEL% >> "%LOG%"
echo SFC finished. Review the log for the final result.
pause
goto MENU

:WINSOCK
cls
echo WARNING: Winsock reset changes Windows network catalog settings.
echo It may affect VPN clients or specialized network software.
echo A Windows restart is normally required.
choice /c YN /n /m "Proceed with netsh winsock reset? (Y/N): "
if errorlevel 2 goto MENU
netsh winsock reset >> "%LOG%" 2>&1
echo Winsock reset completed with exit code %ERRORLEVEL% >> "%LOG%"
echo Restart Windows when convenient. Check VPN and network apps afterward.
pause
goto MENU

:TASKMGR
start "" taskmgr.exe
goto MENU

:RELIABILITY
start "" perfmon /rel
goto MENU

:VMWARE
cls
echo VMware services are shown for inspection only.
sc query type= service state= all | findstr /I "VMware" | tee "%TEMP%\vmware_services_view.txt"
echo.
echo No VMware service or virtual machine setting was changed.
echo VMware service listing requested. >> "%LOG%"
pause
goto MENU

:END
echo.
echo Log saved at: %LOG%
echo No automatic restart has been initiated.
echo Review the log before making further repairs.
endlocal
exit /b 0
