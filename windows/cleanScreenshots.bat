@echo off
set "target=%USERPROFILE%\Pictures\Screenshots"

:: Delete all files in the folder
del /f /s /q "%target%\*.*"

:: Delete all subfolders in the folder
for /d %%x in ("%target%\*") do rd /s /q "%%x"
