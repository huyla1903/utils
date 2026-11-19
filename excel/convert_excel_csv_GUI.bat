@rem @title        Excel / CSV converter (launcher)
@rem @version      0.1.0
@rem @author       La Gia Huy
@rem @since        2026-10-28
@rem @updated      2026-10-28
@rem @engine       Windows batch (cmd.exe)
@rem @target       Windows; Python 3
@rem @about        Installs pandas and openpyxl if needed, then opens convert_excel_csv_GUI.py.
@rem
@echo off
cd /d "%~dp0"
py -3 -m pip install --user --quiet pandas openpyxl
py -3 convert_excel_csv_GUI.py
pause
