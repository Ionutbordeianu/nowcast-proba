@echo off
setlocal DisableDelayedExpansion
title Inventar fisiere descarcate (numai citire)
set "R=D:\inventar.txt"
if not exist D:\ set "R=%USERPROFILE%\Desktop\inventar.txt"
echo  Fac lista fisierelor. Nu deschid, nu mut si nu sterg nimic.
echo  Poate dura cateva minute...
> "%R%" echo === INVENTAR %DATE% %TIME%
>> "%R%" echo === LOC LIBER
for %%d in (C D E F) do if exist %%d:\ >> "%R%" echo --- %%d: & >> "%R%" 2>nul dir %%d:\ /a /-c | findstr /c:"bytes free" /c:"Volume in drive"
call :dosar "%USERPROFILE%\Downloads"
call :dosar "%USERPROFILE%\Desktop"
call :dosar "%USERPROFILE%\Documents"
if exist "%USERPROFILE%\OneDrive\Desktop" call :dosar "%USERPROFILE%\OneDrive\Desktop"
if exist "%USERPROFILE%\OneDrive\Documents" call :dosar "%USERPROFILE%\OneDrive\Documents"
call :dosar "D:\."
if exist E:\ call :dosar "E:\."
>> "%R%" echo === SFARSIT
echo.
echo  GATA. Trimite fisierul:  %R%
echo.
pause
exit /b 0

:dosar
>> "%R%" echo.
>> "%R%" echo === DOSAR %~1
>> "%R%" 2>&1 dir "%~1" /a /o-d /-c /tw
>> "%R%" echo --- marimea subdosarelor, in octeti
for /d %%s in ("%~1\*") do call :marime "%%~fs"
exit /b

:marime
set "N=0"
set "M=0"
for /f "tokens=1,3" %%a in ('dir "%~1" /s /a-l /-c 2^>nul ^| findstr /r /c:"File(s)"') do (
  set "N=%%a"
  set "M=%%b"
)
>> "%R%" echo %M% ; %N% fisiere ; %~1
exit /b
