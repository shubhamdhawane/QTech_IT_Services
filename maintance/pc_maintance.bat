
@echo off
setlocal EnableExtensions
title WINDOWS PC MAINTENANCE TOOLKIT
color 0B

set "REPORT=%USERPROFILE%\Desktop\PC_Repair_Reports"
if not exist "%REPORT%" mkdir "%REPORT%"

:MENU
cls
echo =================================================
echo       WINDOWS PC MAINTENANCE TOOLKIT
echo =================================================
echo.
echo SYSTEM PERFORMANCE
echo 1. System Information
echo 2. CPU and RAM Usage
echo 3. Top CPU Consuming Applications
echo 4. Startup Applications Report
echo.
echo DISK MAINTENANCE
echo 5. Disk Free Space
echo 6. Physical Disk Health
echo 7. Online Disk Scan
echo.
echo LAPTOP MAINTENANCE
echo 8. Battery Health Report
echo.
echo WINDOWS TROUBLESHOOTING
echo 9. Windows Error Report
echo 10. Device Driver Problem Report
echo 11. Windows Update Service Status
echo.
echo OTHER
echo 12. Open Task Manager
echo 13. Open Storage Settings
echo 14. Open Device Manager
echo 0. Exit
echo.
echo Reports saved in:
echo %REPORT%
echo =================================================
set /p choice=Select option:

if "%choice%"=="1" goto SYSINFO
if "%choice%"=="2" goto RAM
if "%choice%"=="3" goto CPU
if "%choice%"=="4" goto STARTUP
if "%choice%"=="5" goto DISKSPACE
if "%choice%"=="6" goto DISKHEALTH
if "%choice%"=="7" goto CHKDSK
if "%choice%"=="8" goto BATTERY
if "%choice%"=="9" goto ERRORS
if "%choice%"=="10" goto DRIVERS
if "%choice%"=="11" goto UPDATE
if "%choice%"=="12" start taskmgr
if "%choice%"=="13" start ms-settings:storagesense
if "%choice%"=="14" start devmgmt.msc
if "%choice%"=="0" exit /b

goto MENU

:SYSINFO
cls
echo Collecting system information...
systeminfo > "%REPORT%\System_Info.txt"
echo Report saved:
echo %REPORT%\System_Info.txt
pause
goto MENU

:RAM
cls
echo MEMORY INFORMATION
powershell -NoProfile -Command "Get-CimInstance Win32_OperatingSystem | Select-Object @{N='TotalRAM_GB';E={[math]::Round($_.TotalVisibleMemorySize/1MB,2)}},@{N='FreeRAM_GB';E={[math]::Round($_.FreePhysicalMemory/1MB,2)}} | Format-List"
echo.
echo CPU LOAD:
powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object Name,LoadPercentage | Format-Table -AutoSize"
pause
goto MENU

:CPU
cls
echo TOP CPU CONSUMING PROCESSES
powershell -NoProfile -Command "Get-Process | Sort-Object CPU -Descending | Select-Object -First 15 Name,Id,CPU,WorkingSet64 | Format-Table -AutoSize"
pause
goto MENU

:STARTUP
cls
echo STARTUP APPLICATIONS
powershell -NoProfile -Command "Get-CimInstance Win32_StartupCommand | Select-Object Name,Command,Location,User | Format-List"
echo.
echo Report only. Review before disabling any startup application.
pause
goto MENU

:DISKSPACE
cls
echo DISK FREE SPACE
powershell -NoProfile -Command "Get-Volume | Format-Table DriveLetter,FileSystemLabel,HealthStatus,SizeRemaining,Size -AutoSize"
pause
goto MENU

:DISKHEALTH
cls
echo PHYSICAL DISK HEALTH
powershell -NoProfile -Command "Get-PhysicalDisk | Format-Table FriendlyName,MediaType,HealthStatus,OperationalStatus,Size -AutoSize"
echo.
echo Some storage controllers do not expose physical disk health.
pause
goto MENU

:CHKDSK
cls
echo ONLINE DISK SCAN
echo This performs an online scan and does not schedule offline repair.
set /p drive=Enter drive letter (example C):
if "%drive%"=="" goto MENU
choice /C YN /M "Run CHKDSK online scan on %drive%:"
if errorlevel 2 goto MENU
chkdsk %drive%: /scan
pause
goto MENU

:BATTERY
cls
echo Generating battery health report...
powercfg /batteryreport /output "%REPORT%\Battery_Report.html"
echo.
echo Battery report:
echo %REPORT%\Battery_Report.html
pause
goto MENU

:ERRORS
cls
echo Collecting recent Windows system errors...
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='System';Level=1,2;StartTime=(Get-Date).AddDays(-7)} -ErrorAction SilentlyContinue | Select-Object TimeCreated,Id,ProviderName,LevelDisplayName,Message | Export-Csv -NoTypeInformation -Encoding UTF8 '%REPORT%\System_Errors.csv'"
echo.
echo Report saved:
echo %REPORT%\System_Errors.csv
pause
goto MENU

:DRIVERS
cls
echo DEVICES WITH REPORTED DRIVER PROBLEMS
powershell -NoProfile -Command "Get-CimInstance Win32_PnPEntity | Where-Object {$_.ConfigManagerErrorCode -ne 0} | Select-Object Name,PNPClass,ConfigManagerErrorCode,Status | Format-Table -Wrap"
pause
goto MENU

:UPDATE
cls
echo WINDOWS UPDATE SERVICES
powershell -NoProfile -Command "Get-Service wuauserv,bits,cryptsvc -ErrorAction SilentlyContinue | Format-Table Name,Status,StartType -AutoSize"
pause
goto MENU
