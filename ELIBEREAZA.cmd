@echo off
setlocal
title Elibereaza loc pe partitia de pornire
set "B=D:\Copie_EFI"
set "R=D:\efi_rezultat.txt"
set "F=087FD"
echo.
fltmc >nul 2>&1
if errorlevel 1 (
  echo  Lipsesc drepturile de administrator.
  echo  Inchide fereastra, clic dreapta pe ELIBEREAZA si alege "Run as administrator".
  pause
  exit /b 1
)
if not exist D:\ (
  echo  Nu gasesc discul D:. Nu s-a schimbat nimic.
  pause
  exit /b 2
)
reg query HKLM\HARDWARE\DESCRIPTION\System\BIOS /v BaseBoardProduct | findstr /i /e /c:" 87CB" >nul
if errorlevel 1 (
  echo  Placa acestui calculator nu este 87CB. Programul nu este pentru el. Nu s-a schimbat nimic.
  pause
  exit /b 3
)
if exist "%B%" (
  echo  Dosarul %B% exista deja, de la o rulare anterioara. Nu s-a schimbat nimic.
  echo  Scrie-i lui Claude acest mesaj.
  pause
  exit /b 4
)
set "L="
for %%x in (Y X W V U T S R Q) do if not defined L (
  mountvol %%x: /L >nul 2>&1
  if errorlevel 1 if not exist %%x:\ set "L=%%x:"
)
if not defined L (
  echo  Nu am gasit o litera libera. Nu s-a schimbat nimic.
  pause
  exit /b 5
)
mountvol %L% /S >nul 2>&1
if errorlevel 1 (
  echo  Partitia de pornire nu s-a putut deschide. Nu s-a schimbat nimic.
  pause
  exit /b 6
)
set "H=%L%\EFI\HP\BIOS"
set "OK=1"
for %%d in (Current Previous) do call :marime "%H%\%%d\%F%.bin"
if not exist "%H%\New\087CB.bin" set "OK=0"
if "%OK%"=="0" (
  echo  Fisierele nu arata ca in raport. Nu s-a schimbat nimic.
  mountvol %L% /D
  pause
  exit /b 7
)
echo  Mut 4 fisiere vechi HP, pentru alta placa (87FD), in %B%.
echo  Fisierele Windows si cele pentru placa ta (87CB) raman neatinse.
echo.
set "A="
set /p "A= Scrie DA si apasa Enter ca sa continui: "
if /i not "%A%"=="DA" (
  echo  Oprit. Nu s-a schimbat nimic.
  mountvol %L% /D
  pause
  exit /b 8
)
echo.
echo  1. Copiez pe D:
for %%d in (Current Previous) do for %%e in (bin sig) do call :copiaza %%d %%e
if "%OK%"=="0" (
  echo  Copia nu este identica. Originalele au ramas la locul lor.
  mountvol %L% /D
  pause
  exit /b 9
)
echo  2. Copiile sunt identice. Scot originalele.
for %%d in (Current Previous) do for %%e in (bin sig) do del /f "%H%\%%d\%F%.%%e"
for %%d in (Current Previous) do for %%e in (bin sig) do if exist "%H%\%%d\%F%.%%e" set "OK=0"
> "%R%" echo === REZULTAT %DATE% %TIME%  OK=%OK%
>> "%R%" fsutil volume diskfree %L%
>> "%R%" dir %L%\EFI\HP\BIOS /s /a /-c
>> "%R%" dir "%B%" /s /a /-c
echo  3. Loc liber acum:
fsutil volume diskfree %L% | findstr /c:"Total free bytes"
mountvol %L% /D
echo.
if "%OK%"=="1" (echo  GATA. Nu sterge dosarul %B%.) else (echo  NU s-au putut scoate toate fisierele.)
echo  Trimite-i lui Claude o poza cu aceasta fereastra.
echo.
pause
if "%OK%"=="1" (exit /b 0) else (exit /b 10)

:marime
if not exist "%~1" set "OK=0"
if not "%~z1"=="16777216" set "OK=0"
exit /b

:copiaza
if not exist "%B%\%1" mkdir "%B%\%1"
copy /b /v "%H%\%1\%F%.%2" "%B%\%1\%F%.%2" >nul
if errorlevel 1 set "OK=0"
fc /b "%H%\%1\%F%.%2" "%B%\%1\%F%.%2" >nul
if errorlevel 1 set "OK=0"
exit /b
