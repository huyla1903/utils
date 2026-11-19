@rem @title        Clean Screenshots
@rem @version      0.1.0
@rem @author       La Gia Huy
@rem @since        2026-11-06
@rem @updated      2026-11-06
@rem @engine       Windows batch (cmd.exe)
@rem @target       Windows
@rem @about        Deletes everything in %USERPROFILE%\Pictures\Screenshots without asking.
@rem
@echo off
set "target=%USERPROFILE%\Pictures\Screenshots"

:: Delete all files in the folder
del /f /s /q "%target%\*.*"

:: Delete all subfolders in the folder
for /d %%x in ("%target%\*") do rd /s /q "%%x"
