
@echo off
setlocal EnableExtensions
title WINDOWS NETWORK REPAIR TOOLKIT
color 0A

:MENU
cls
echo ==============================================
echo          WINDOWS NETWORK REPAIR TOOLKIT
echo ==============================================
echo.
echo DIAGNOSTICS
echo 1. Check network adapter
echo 2. Check IP configuration
echo 3. Test internet connectivity
echo 4. Test DNS resolution
echo 5. Test website HTTPS connectivity
echo 6. Check Wi-Fi connection
echo 7. Check proxy configuration
echo.
echo NETWORK REPAIR
echo 8. Flush DNS cache
echo 9. Release and renew IP address
echo 10. Reset Winsock
echo 11. Reset TCP/IP
echo 12. Reset WinHTTP proxy
echo 13. Open Network Settings
echo.
echo 0. Exit
echo ==============================================
set /p choice=Select option:

if "%choice%"=="1" goto ADAPTER
if "%choice%"=="2" goto IP
if "%choice%"=="3" goto INTERNET
if "%choice%"=="4" goto DNSCHECK
if "%choice%"=="5" goto HTTPS
if "%choice%"=="6" goto WIFI
if "%choice%"=="7" goto PROXY
if "%choice%"=="8" goto FLUSHDNS
if "%choice%"=="9" goto RENEW
if "%choice%"=="10" goto WINSOCK
if "%choice%"=="11" goto TCPIP
if "%choice%"=="12" goto RESETPROXY
if "%choice%"=="13" start ms-settings:network-status
if "%choice%"=="0" exit /b

goto MENU

:ADAPTER
cls
echo NETWORK ADAPTER STATUS
powershell -NoProfile -Command "Get-NetAdapter | Format-Table Name,Status,LinkSpeed -AutoSize"
pause
goto MENU

:IP
cls
echo IP CONFIGURATION
ipconfig /all
pause
goto MENU

:INTERNET
cls
echo Testing internet connectivity...
echo.
echo Testing IP connectivity:
ping 1.1.1.1 -n 4
echo.
echo Testing Google DNS:
ping 8.8.8.8 -n 4
pause
goto MENU

:DNSCHECK
cls
echo Testing DNS resolution...
nslookup www.google.com
echo.
nslookup www.microsoft.com
pause
goto MENU

:HTTPS
cls
echo Testing HTTPS connectivity...
powershell -NoProfile -Command "Test-NetConnection www.microsoft.com -Port 443"
pause
goto MENU

:WIFI
cls
echo WIFI CONNECTION INFORMATION
netsh wlan show interfaces
echo.
echo WIFI DRIVER INFORMATION
netsh wlan show drivers
pause
goto MENU

:PROXY
cls
echo CURRENT WINHTTP PROXY CONFIGURATION
netsh winhttp show proxy
echo.
echo USER INTERNET PROXY SETTINGS:
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyServer
pause
goto MENU

:FLUSHDNS
cls
echo This clears the local DNS resolver cache.
choice /C YN /M "Continue"
if errorlevel 2 goto MENU
ipconfig /flushdns
pause
goto MENU

:RENEW
cls
echo WARNING: Internet may disconnect temporarily.
echo Do not run during remote support.
choice /C YN /M "Release and renew DHCP IP address"
if errorlevel 2 goto MENU
ipconfig /release
ipconfig /renew
pause
goto MENU

:WINSOCK
cls
echo WARNING:
echo Winsock reset can affect VPN and network software.
echo Restart may be required.
choice /C YN /M "Reset Winsock"
if errorlevel 2 goto MENU
netsh winsock reset
pause
goto MENU

:TCPIP
cls
echo WARNING:
echo TCP/IP reset may affect static IP, DNS and VPN settings.
echo Record existing configuration first.
choice /C YN /M "Reset TCP/IP"
if errorlevel 2 goto MENU
netsh int ip reset
pause
goto MENU

:RESETPROXY
cls
echo WARNING:
echo This removes the WinHTTP proxy configuration.
echo It can break corporate proxy connectivity.
netsh winhttp show proxy
choice /C YN /M "Reset WinHTTP proxy to direct access"
if errorlevel 2 goto MENU
netsh winhttp reset proxy
pause
goto MENU
