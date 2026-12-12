 
@echo off
title Windows Software and Network Repair
color 0A

:MENU
cls
echo ==========================================
echo       WINDOWS REPAIR TOOLKIT
echo ==========================================
echo.
echo 1. Repair Windows System Files
echo 2. Repair Windows Image (DISM)
echo 3. Flush DNS
echo 4. Reset Winsock
echo 5. Reset TCP/IP
echo 6. Renew IP Address
echo 7. Restart DNS Client
echo 8. Restart Print Spooler
echo 9. Check Internet Connection
echo 10. Check Proxy Settings
echo 11. Open Windows Update Troubleshooter
echo 0. Exit
echo.
set /p ch=Select option:

if "%ch%"=="1" sfc /scannow
if "%ch%"=="2" DISM /Online /Cleanup-Image /RestoreHealth
if "%ch%"=="3" ipconfig /flushdns
if "%ch%"=="4" netsh winsock reset
if "%ch%"=="5" netsh int ip reset
if "%ch%"=="6" ipconfig /release ^& ipconfig /renew
if "%ch%"=="7" net stop dnscache ^& net start dnscache
if "%ch%"=="8" net stop spooler ^& net start spooler
if "%ch%"=="9" ping 1.1.1.1 -n 4
if "%ch%"=="10" netsh winhttp show proxy
if "%ch%"=="11" start ms-settings:troubleshoot
if "%ch%"=="0" exit

echo.
echo Operation completed. Check messages above.
pause
goto MENU
