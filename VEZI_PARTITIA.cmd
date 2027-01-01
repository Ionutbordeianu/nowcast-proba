@echo off
setlocal
title Verificare partitie de pornire (numai citire)
set "R=D:\efi.txt"
if not exist D:\ set "R=%USERPROFILE%\Desktop\efi.txt"
fltmc >nul 2>&1
if errorlevel 1 (
  echo.
  echo  Lipsesc drepturile de administrator.
  echo  Inchide fereastra, clic dreapta pe VEZI_PARTITIA si alege "Run as administrator".
  echo.
  pause
  exit /b 1
)
set "L="
for %%x in (Y X W V U T S R Q) do if not defined L (
  mountvol %%x: /L >nul 2>&1
  if errorlevel 1 if not exist %%x:\ set "L=%%x:"
)
if not defined L (
  echo  Nu am gasit o litera libera. Nu s-a schimbat nimic.
  pause
  exit /b 2
)
mountvol %L% /S >nul 2>&1
if errorlevel 1 (
  echo  Partitia de pornire nu s-a putut deschide. Nu s-a schimbat nimic.
  mountvol %L% /S
  pause
  exit /b 3
)
echo  Citesc partitia de pornire. Nu sterg si nu modific nimic...
> "%R%" echo === VERIFICARE EFI %DATE% %TIME%
>> "%R%" ver
>> "%R%" echo === SPATIU
>> "%R%" fsutil volume diskfree %L%
>> "%R%" echo === FISIERE
>> "%R%" dir %L%\ /s /a /-c
>> "%R%" echo === BITLOCKER C:
>> "%R%" manage-bde -status C: 2>&1
>> "%R%" echo === CALCULATOR
>> "%R%" reg query HKLM\HARDWARE\DESCRIPTION\System\BIOS
mountvol %L% /D
if exist %L%\ (echo  ATENTIE: litera %L% a ramas; dispare la repornire.) else (echo  Litera folosita a fost scoasa.)
>> "%R%" echo === SFARSIT
echo.
echo  GATA. Trimite fisierul:  %R%
echo.
pause
