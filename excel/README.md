# excel

Small Python tools for Excel and CSV files.

## Requirements

- Python 3 with Tkinter
- `pip install -r requirements.txt` (pandas, openpyxl). `convert_excel_csv_GUI.bat` installs them for you.

## Tools

| Script | What it does |
|---|---|
| `convert_excel_csv_GUI.bat` | Double-click it. It installs the packages, then opens a window: pick an `.xlsx`/`.xls` to save as CSV, or a `.csv` to save as `.xlsx`. |
| `convert_excel_csv.py` | Same conversion from the command line. `python convert_excel_csv.py a.csv b.xlsx` converts those files next to themselves. With no arguments it asks `E` (Excel → CSV) or `C` (CSV → Excel) and converts every matching file in the script's folder. |
| `separating_excel.py` | Splits every `.xlsx` in a chosen folder into three files (`<name>_part1..3.xlsx`), each with the header row. Files up to 51 rows are split at rows 2–19 / 20–32 / 33–51. Longer files are split into three equal groups of the merged-cell blocks in column E. Values only; formatting isn't copied. |

## Conversion details

- All cells are read as text, so leading zeros, IDs and dates are kept as they are.
- CSVs are written as UTF-8 with BOM so Excel opens Danish/German characters correctly. When reading, UTF-8 is tried first, then cp1252 and Latin-1.
- Excel output gets wrapped text, column widths fitted to the content (12–80), and a frozen header row.
