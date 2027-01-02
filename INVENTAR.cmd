@echo off
setlocal DisableDelayedExpansion
title Inventar fisiere descarcate (numai citire)
set "R=D:\inventar.txt"
if not exist D:\ set "R=%USERPROFILE%\Desktop\inventar.txt"
echo  Fac lista fisierelor. Nu deschid, nu mut si nu sterg nimic.
echo  Poate dura cateva minute...
> "%R%" echo === INVENTAR %DATE% %TIME%
>> "%R%" echo === LOC LIBER
for %%d in (C D E F) do if exist %%d:\ (
  >> "%R%" echo --- %%d:
  (dir %%d:\ /a /-c 2>nul | findstr /c:"bytes free" /c:"Volume in drive") >> "%R%"
)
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
for /d %%s in ("%~1\*") do (
  set "S=%%~fs"
  call :marime
)
exit /b

:marime
set "N=0"
set "M=0"
dir "%S%" /s /a-l /-c 2>nul | findstr /c:"File(s)" > "%TEMP%\inventar_tmp.txt"
for /f "usebackq tokens=1,3" %%a in ("%TEMP%\inventar_tmp.txt") do (
  set "N=%%a"
  set "M=%%b"
)
setlocal EnableDelayedExpansion
>> "!R!" echo !M! ; !N! fisiere ; !S!
endlocal
exit /b
