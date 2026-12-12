
@echo off
setlocal EnableExtensions
title WINDOWS SOFTWARE REPAIR TOOLKIT
color 0B

:MENU
cls
echo ==========================================
echo       WINDOWS SOFTWARE REPAIR TOOLKIT
echo ==========================================
echo.
echo 1. Scan Windows system files
echo 2. Repair Windows image using DISM
echo 3. Repair corrupted system files
echo 4. Check Windows Update services
echo 5. Open Windows Update settings
echo 6. Restart Print Spooler
echo 7. Check important Windows services
echo 8. Open Installed Applications
echo 9. Open Startup Applications
echo 0. Exit
echo.
set /p choice=Select option:

if "%choice%"=="1" goto VERIFY
if "%choice%"=="2" goto DISM
if "%choice%"=="3" goto SFC
if "%choice%"=="4" goto UPDATE
if "%choice%"=="5" start ms-settings:windowsupdate
if "%choice%"=="6" goto SPOOLER
if "%choice%"=="7" goto SERVICES
if "%choice%"=="8" start ms-settings:appsfeatures
if "%choice%"=="9" start ms-settings:startupapps
if "%choice%"=="0" exit /b

goto MENU

:VERIFY
echo.
echo Checking Windows system files...
sfc /verifyonly
pause
goto MENU

:DISM
echo.
echo DISM Windows image repair
echo This process may take some time.
choice /C YN /M "Continue"
if errorlevel 2 goto MENU
DISM /Online /Cleanup-Image /RestoreHealth
pause
goto MENU

:SFC
echo.
echo Scanning and repairing Windows files...
sfc /scannow
pause
goto MENU

:UPDATE
echo.
echo Windows Update service status:
powershell -NoProfile -Command "Get-Service wuauserv,bits,cryptsvc -ErrorAction SilentlyContinue | Format-Table Name,Status,StartType -AutoSize"
pause
goto MENU

:SPOOLER
echo.
echo Restarting Print Spooler...
choice /C YN /M "Continue"
if errorlevel 2 goto MENU
net stop spooler
net start spooler
pause
goto MENU

:SERVICES
echo.
echo Important Windows service status:
powershell -NoProfile -Command "Get-Service EventLog,Winmgmt,Schedule,Spooler,wuauserv,bits,cryptsvc -ErrorAction SilentlyContinue | Format-Table Name,Status,StartType -AutoSize"
pause
goto MENU
