@echo off
setlocal
title Verificare Windows Update (numai citire)
set "R=D:\retea.txt"
if not exist D:\ set "R=%USERPROFILE%\Desktop\retea.txt"
fltmc >nul 2>&1
if errorlevel 1 (
  echo  Lipsesc drepturile de administrator.
  echo  Inchide fereastra, clic dreapta pe VEZI_RETEAUA si alege "Run as administrator".
  pause
  exit /b 1
)
echo  Verific, fara sa schimb nimic. Dureaza un minut sau doua...
> "%R%" echo === RETEA %DATE% %TIME%
>> "%R%" ver
>> "%R%" echo === LIMBA
>> "%R%" dism /online /english /get-intl
>> "%R%" dism /online /english /get-currentedition
>> "%R%" echo === LOC LIBER
>> "%R%" fsutil volume diskfree C:
>> "%R%" fsutil volume diskfree D:
>> "%R%" echo === HOSTS
>> "%R%" findstr /r /v /c:"^ *#" /c:"^ *$" "%SystemRoot%\System32\drivers\etc\hosts"
>> "%R%" echo === PROXY
>> "%R%" netsh winhttp show proxy
>> "%R%" reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable
>> "%R%" echo === DNS
>> "%R%" netsh interface ip show dnsservers
for %%h in (www.microsoft.com go.microsoft.com download.microsoft.com software-static.download.prss.microsoft.com dl.delivery.mp.microsoft.com fe3cr.delivery.mp.microsoft.com slscr.update.microsoft.com ctldl.windowsupdate.com) do (
  >> "%R%" echo --- %%h
  >> "%R%" 2>&1 nslookup -timeout=5 %%h
  >> "%R%" 2>&1 ping -n 1 -w 1500 %%h
)
>> "%R%" echo === POLITICI
>> "%R%" 2>&1 reg query HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate /s
>> "%R%" echo === SERVICII
for %%s in (wuauserv bits cryptsvc dosvc UsoSvc TrustedInstaller WaaSMedicSvc Dnscache) do (
  >> "%R%" 2>&1 sc query %%s
  >> "%R%" 2>&1 sc qc %%s
)
>> "%R%" echo === ANTIVIRUS
>> "%R%" 2>&1 reg query "HKLM\SOFTWARE\Microsoft\Security Center\Provider\Av" /s /v DISPLAYNAME
>> "%R%" echo === SFARSIT
echo.
echo  GATA. Trimite fisierul:  %R%
echo.
pause
