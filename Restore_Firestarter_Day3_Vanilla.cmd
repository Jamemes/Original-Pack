@echo off
setlocal
rem Only move known Original-Pack day-three overrides and diagnostics.
for %%I in ("%~dp0..\..") do set "GAME=%%~fI"
if not exist "%GAME%\assets\" (
 echo Run this file from PAYDAY 2\mods\Original-Pack.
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
set "BACKUP=%GAME%\Original-Pack-Day3-Backup-%RANDOM%-%RANDOM%"
if exist "%BACKUP%\" (
 echo Backup directory already exists. Run the script again.
 pause
 exit /b 1
)
set "OV=%GAME%\assets\mod_overrides"
call :stash "%OV%\Original-Pack-U2-Bank-Ceiling-Test" "Bank-Ceiling-Test" || goto fail
call :stash "%OV%\Original-Pack-U2-Firestarter-Lighting\levels\narratives\h_firestarter\stage_3" "Firestarter-Lighting-stage_3" || goto fail
call :stash "%OV%\Original-Pack-U2-Lighting\levels\narratives\h_firestarter\stage_3" "U2-Lighting-stage_3" || goto fail
call :stash "%OV%\Original-Pack-U2-Firestarter-Briefing\levels\narratives\h_firestarter\stage_3" "Firestarter-Briefing-stage_3" || goto fail
call :stash "%GAME%\mods\BankGeometryProbe" "BankGeometryProbe" || goto fail
call :stash "%~dp0hooks\maps_u2\firestarter_bank_visibility.lua" "firestarter_bank_visibility.lua" || goto fail
call :stash "%~dp0assets\firestarter_geometry" "firestarter_geometry" || goto fail
call :stash "%~dp0Install_Firestarter_Bank_Ceiling.cmd" "Install_Firestarter_Bank_Ceiling.cmd" || goto fail
call :stash "%~dp0assets\firestarter_lighting\lights.part12" "lights.part12" || goto fail
call :stash "%~dp0assets\firestarter_lighting\lights.part13" "lights.part13" || goto fail
echo Firestarter day 3 override cleanup complete.
echo First and second day lighting directories were not touched.
if exist "%BACKUP%\" echo Moved obsolete files into "%BACKUP%".
pause
exit /b 0
:stash
if not exist "%~1" exit /b 0
if not exist "%BACKUP%\" mkdir "%BACKUP%" || exit /b 1
move "%~1" "%BACKUP%\%~2" >nul || exit /b 1
exit /b 0
:fail
echo Cleanup stopped; check the paths above and "%BACKUP%".
echo No unrelated files have been removed.
pause
exit /b 1
