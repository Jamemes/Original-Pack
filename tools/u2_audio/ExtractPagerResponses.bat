@echo off
setlocal
cd /d "%~dp0"
set "SOURCE=%~1"
if not defined SOURCE (
  echo Drag your local Update 2 game folder or ZIP here.
  set /p "SOURCE=Source: "
)
set "SOURCE=%SOURCE:"=%"
where py.exe >nul 2>nul
if not errorlevel 1 (
  py -3 "%~dp0extract_classic_pager_responses.py" "%SOURCE%" "%~dp0ClassicPagerResponses.zip"
) else (
  python "%~dp0extract_classic_pager_responses.py" "%SOURCE%" "%~dp0ClassicPagerResponses.zip"
)
if errorlevel 1 (
  echo Exports failed. Please copy this error to James.
) else (
  echo Done: ClassicPagerResponses.zip
)
pause
