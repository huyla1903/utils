@rem @title        Sort Files (launcher)
@rem @version      0.1.0
@rem @author       La Gia Huy
@rem @since        2026-11-06
@rem @updated      2026-11-06
@rem @engine       Windows batch (cmd.exe)
@rem @target       Windows
@rem @about        Copy into any folder and double-click: runs SortFiles.ps1 on that folder.
@rem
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
