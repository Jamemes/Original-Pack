@echo off
setlocal
rem Install only after closing PAYDAY 2; native DDS overrides, no Wren hooks.
for %%I in ("%~dp0..\..") do set "GAME=%%~fI"
if not exist "%GAME%\assets\" (
 echo Install Original-Pack in PAYDAY 2\mods\Original-Pack first.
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
set "DEST=%GAME%\assets\mod_overrides\Original-Pack-U2-Firestarter-Lighting"
if exist "%DEST%\" (
 echo Already installed or existing override. Move it outside mod_overrides before reinstalling.
 pause
 exit /b 1
)
if exist "%GAME%\assets\mod_overrides\Original-Pack-U2-Lighting\levels\narratives\h_firestarter\" (
 echo Move ONLY the old h_firestarter subdirectory out of Original-Pack-U2-Lighting before installing.
 pause
 exit /b 1
)
where tar.exe >nul 2>&1 || (echo Windows tar.exe is required. & pause & exit /b 1)
where certutil.exe >nul 2>&1 || (echo Windows certutil.exe is required. & pause & exit /b 1)
set "STAGE=%GAME%\assets\Original-Pack-Firestarter-Staging-%RANDOM%-%RANDOM%"
if exist "%STAGE%\" exit /b 1
mkdir "%STAGE%" || exit /b 1
copy /b "%~dp0assets\firestarter_lighting\lights.part00"+"%~dp0assets\firestarter_lighting\lights.part01"+"%~dp0assets\firestarter_lighting\lights.part02"+"%~dp0assets\firestarter_lighting\lights.part03"+"%~dp0assets\firestarter_lighting\lights.part04"+"%~dp0assets\firestarter_lighting\lights.part05"+"%~dp0assets\firestarter_lighting\lights.part06"+"%~dp0assets\firestarter_lighting\lights.part07"+"%~dp0assets\firestarter_lighting\lights.part08"+"%~dp0assets\firestarter_lighting\lights.part09"+"%~dp0assets\firestarter_lighting\lights.part10"+"%~dp0assets\firestarter_lighting\lights.part11"+"%~dp0assets\firestarter_lighting\lights.part12"+"%~dp0assets\firestarter_lighting\lights.part13" "%STAGE%\lighting.zip" >nul || goto fail
certutil -hashfile "%STAGE%\lighting.zip" SHA256 | findstr /i "7d4eb9bd8a4a1778809530af930bbcd3ff0f9e6ac171b08fee5d600731ad3644" >nul || goto fail
tar.exe -xf "%STAGE%\lighting.zip" -C "%STAGE%" || goto fail
del "%STAGE%\lighting.zip"
if not exist "%GAME%\assets\mod_overrides\" mkdir "%GAME%\assets\mod_overrides" || goto fail
move "%STAGE%" "%DEST%" >nul || goto fail
echo Installed 446 source DDS textures. Restart the game.
echo To disable, move Original-Pack-U2-Firestarter-Lighting outside mod_overrides.
pause
exit /b 0
:fail
echo Installation stopped. No existing override was replaced; inspect %STAGE%.
pause
exit /b 1
