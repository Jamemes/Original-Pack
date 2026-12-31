@echo off
setlocal
rem Run only after closing PAYDAY 2. This installs four converted U2 clips.
for %%I in ("%~dp0..\..") do set "GAME=%%~fI"
set "SRC=%~dp0assets\x64\anims\shared\special"
set "DST=%GAME%\assets\mod_overrides\Original-Pack-U2-Lobby\anims\shared\special"
if not exist "%GAME%\assets\" (
 echo ERROR: Install the mod in PAYDAY 2\mods\Original-Pack before running this file.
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
for %%N in (1 2 3 4) do if not exist "%SRC%\criminal_idle_%%N.animation" (
 echo ERROR: Missing converted clip %%N.
 pause
 exit /b 1
)
if not exist "%DST%\" mkdir "%DST%" || exit /b 1
for %%N in (1 2 3 4) do (
 copy /Y "%SRC%\criminal_idle_%%N.animation" "%DST%\criminal_idle_%%N.animation" >nul || exit /b 1
 fc /B "%SRC%\criminal_idle_%%N.animation" "%DST%\criminal_idle_%%N.animation" >nul || exit /b 1
)
rem Disable the earlier experimental Wren override to avoid duplicate paths.
if exist "%~dp0enable_lobby_animations.txt" type nul > "%~dp0disable_lobby_animations.txt"
echo Installed and verified 4 native x64 lobby animations.
echo Restart PAYDAY 2. To undo, move assets\mod_overrides\Original-Pack-U2-Lobby out of mod_overrides.
pause
