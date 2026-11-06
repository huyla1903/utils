@echo off
cd /d "%~dp0"
py -3 -m pip install --user --quiet pandas openpyxl
py -3 convert_excel_csv_GUI.py
pause
