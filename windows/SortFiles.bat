@echo off
rem Copy this .bat into any folder and double-click it to sort that folder.
rem It always runs the script from the fixed location below.
set "SCRIPT=%OneDriveCommercial%\Projects\utils\windows\SortFiles.ps1"

if not exist "%SCRIPT%" (
    echo Cannot find %SCRIPT%
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Path "%~dp0." -Launcher "%~nx0" %*
