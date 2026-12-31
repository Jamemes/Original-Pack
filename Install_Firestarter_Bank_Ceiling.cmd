@echo off
setlocal
rem Native model override confirmed visually in the 0.1.48 test.
for %%I in ("%~dp0..\..") do set "GAME=%%~fI"
if not exist "%GAME%\assets\" (
 echo Install Original-Pack into PAYDAY 2\mods\Original-Pack first.
 pause
 exit /b 1
)
for %%E in (payday2_win64_release.exe payday2_win32_release.exe PAYDAY2.exe) do (
 tasklist /FI "IMAGENAME eq %%E" /NH | find /I "%%E" >nul
 if not errorlevel 1 (
  echo Close PAYDAY 2 first.
  pause
  exit /b 1
 )
)
set "SOURCE=%~dp0assets\firestarter_geometry\bnk_int_ceiling.model"
set "DEST=%GAME%\assets\mod_overrides\Original-Pack-U2-Bank-Ceiling-Test\units\payday2\architecture\bnk"
set "HASH=41f72af461fe536140986b391aa413fe3557261b7137272aed4dcb5b704c9843"
where certutil.exe >nul 2>&1 || (echo Windows certutil.exe is required. & pause & exit /b 1)
certutil -hashfile "%SOURCE%" SHA256 | findstr /i "%HASH%" >nul || goto fail
if exist "%DEST%\bnk_int_ceiling.model" (
 certutil -hashfile "%DEST%\bnk_int_ceiling.model" SHA256 | findstr /i "%HASH%" >nul
 if not errorlevel 1 (
  echo The verified ceiling override is already installed.
  pause
  exit /b 0
 )
 echo A different model exists at the destination. Move it outside mod_overrides first.
 pause
 exit /b 1
)
if not exist "%DEST%\" mkdir "%DEST%" || goto fail
copy /b "%SOURCE%" "%DEST%\bnk_int_ceiling.model" >nul || goto fail
certutil -hashfile "%DEST%\bnk_int_ceiling.model" SHA256 | findstr /i "%HASH%" >nul || goto fail
echo Installed original ceiling render geometry. This shared asset affects bank variants.
echo To disable, move Original-Pack-U2-Bank-Ceiling-Test outside mod_overrides.
pause
exit /b 0
:fail
echo Verify the model file and destination before retrying.
pause
exit /b 1
