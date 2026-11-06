# excel

Python tools for Excel/CSV files. See README.md for what each script does.

- `convert_excel_csv.py` holds the shared `read_csv()` / `write_excel()` helpers; `convert_excel_csv_GUI.py` imports them, so keep their signatures stable.
- Read everything as text (`dtype=str, keep_default_na=False`) so IDs, leading zeros and dates aren't changed.
- Write CSV as `utf-8-sig`. When reading CSV, try the encodings in `ENCODINGS` in order.
- `separating_excel.py` has its split rows hard-coded for one job's sheet layout (rows 2–19 / 20–32 / 33–51, merged blocks in column E). Ask before changing them.
- No automated tests. Test with a small CSV that has non-ASCII characters and a multi-line cell, and open the result in Excel.
