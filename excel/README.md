# excel

Small Python tools for Excel and CSV files.

## 💡 Motivation

Opening or saving CSVs in Excel often breaks the data: leading zeros and IDs get turned into numbers, dates get reformatted, and Danish/German characters show up garbled. These tools convert between Excel and CSV while keeping every cell as text and writing CSVs that Excel opens correctly.

`separating_excel.py` handles another repeated job: splitting a batch of spreadsheets into three parts each, with the header row on every part.

## 🚀 Quick Start

1. Install [Python 3](https://www.python.org/downloads/) with Tkinter (included in the standard Windows installer).
2. Install the packages (pandas, openpyxl):

```bash
pip install -r requirements.txt
```

3. Double-click `convert_excel_csv_GUI.bat` and pick a file. The `.bat` installs the packages for you, so step 2 is optional if you only use it.

Or from the command line:

```bash
python convert_excel_csv.py data.csv
```

This writes `data.xlsx` next to `data.csv`.

## 📖 Usage

| Script | What it does |
|---|---|
| `convert_excel_csv_GUI.bat` | Double-click it. It installs the packages, then opens a window: pick an `.xlsx`/`.xls` to save as CSV, or a `.csv` to save as `.xlsx`. |
| `convert_excel_csv.py` | Same conversion from the command line. `python convert_excel_csv.py a.csv b.xlsx` converts those files next to themselves. With no arguments it asks `E` (Excel → CSV) or `C` (CSV → Excel) and converts every matching file in the script's folder. |
| `separating_excel.py` | Splits every `.xlsx` in a chosen folder into three files (`<name>_part1..3.xlsx`), each with the header row. Files up to 51 rows are split at rows 2–19 / 20–32 / 33–51. Longer files are split into three equal groups of the merged-cell blocks in column E. Values only; formatting isn't copied. |

### Conversion details

- All cells are read as text, so leading zeros, IDs and dates are kept as they are.
- CSVs are written as UTF-8 with BOM so Excel opens Danish/German characters correctly. When reading, UTF-8 is tried first, then cp1252 and Latin-1.
- Excel output gets wrapped text, column widths fitted to the content (12–80), and a frozen header row.

## 🤝 Contributing

### Clone the repo

This folder is part of the [utils](../README.md) repo:

```bash
git clone https://github.com/huyla1903/utils.git
cd utils/excel
```

### Run it locally

There is no build step. Install the packages and run a script directly:

```bash
pip install -r requirements.txt
python convert_excel_csv.py sample.csv
python convert_excel_csv_GUI.py
python separating_excel.py
```

`convert_excel_csv_GUI.py` imports `read_csv()` and `write_excel()` from `convert_excel_csv.py`, so keep their signatures stable. The split rows in `separating_excel.py` are hard-coded for one job's sheet layout; ask before changing them. See [CLAUDE.md](CLAUDE.md) for the other conventions.

### Test your changes

There are no automated tests. Before opening a pull request, test with a small CSV that has non-ASCII characters (e.g. `æ ø å ü ß`), a value with leading zeros and a multi-line cell:

- convert it to `.xlsx` and open the result in Excel: characters, leading zeros and line breaks must be intact, and the header row frozen,
- convert that `.xlsx` back to CSV and open it in Excel: it should look the same.

For `separating_excel.py`, use copies of sample files in a test folder and check the three `_part` files.

### Submit a pull request

If you'd like to contribute, please fork the repository and open a pull request to the `main` branch.
