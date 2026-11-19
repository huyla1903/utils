"""
@title        Excel / CSV converter
@version      0.1.0
@author       La Gia Huy
@since        2026-10-28
@updated      2026-10-28
@engine       Python 3
@target       Windows; pandas, openpyxl
@about        Converts Excel files to CSV and CSV files to .xlsx, keeping every cell as text.
"""

import os
import sys
import pandas as pd
from openpyxl.styles import Alignment

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ENCODINGS = ['utf-8-sig', 'cp1252', 'latin-1']


def read_csv(csv_path):
    """Read a CSV as text, trying common encodings (UTF-8 first, then Windows/Latin-1)."""
    for encoding in ENCODINGS:
        try:
            df = pd.read_csv(csv_path, encoding=encoding, dtype=str, keep_default_na=False)
            # Windows line breaks inside cells show up doubled in Excel
            return df.replace({'\r\n': '\n', '\r': '\n'}, regex=True)
        except UnicodeDecodeError:
            continue
    raise ValueError(f"Could not decode '{csv_path}' with any of {ENCODINGS}")


def write_excel(df, excel_path):
    """Write a DataFrame to .xlsx with wrapped text and sensible column widths."""
    with pd.ExcelWriter(excel_path, engine='openpyxl') as writer:
        df.to_excel(writer, index=False)
        ws = writer.sheets['Sheet1']
        for col in ws.columns:
            longest = max((len(line) for c in col for line in str(c.value or '').splitlines()), default=10)
            ws.column_dimensions[col[0].column_letter].width = min(max(longest + 2, 12), 80)
            for c in col:
                c.alignment = Alignment(wrap_text=True, vertical='top')
        ws.freeze_panes = 'A2'


def excel_to_csv(excel_path, csv_path):
    """Convert an Excel file to a CSV file."""
    try:
        df = pd.read_excel(excel_path, dtype=str, keep_default_na=False)
        # utf-8-sig so Excel opens umlauts etc. correctly
        df.to_csv(csv_path, index=False, encoding='utf-8-sig')
        print(f"Successfully converted '{excel_path}' to '{csv_path}'.")
    except Exception as e:
        print(f"Error converting Excel to CSV: {e}")


def csv_to_excel(csv_path, excel_path):
    """Convert a CSV file to an Excel file."""
    try:
        write_excel(read_csv(csv_path), excel_path)
        print(f"Successfully converted '{csv_path}' to '{excel_path}'.")
    except Exception as e:
        print(f"Error converting CSV to Excel: {e}")


def convert_file(path):
    """Convert a single file based on its extension."""
    base, ext = os.path.splitext(path)
    ext = ext.lower()
    if ext in ('.xlsx', '.xls'):
        excel_to_csv(path, base + '.csv')
    elif ext == '.csv':
        csv_to_excel(path, base + '.xlsx')
    else:
        print(f"Skipping unsupported file: {path}")


def convert_all(directory, extensions, func, new_ext):
    for file in os.listdir(directory):
        if file.lower().endswith(extensions):
            path = os.path.join(directory, file)
            func(path, os.path.splitext(path)[0] + new_ext)


if __name__ == "__main__":
    # Usage: python convert_excel_csv.py [file1.csv file2.xlsx ...]
    # With no arguments, asks for a direction and converts everything in the script's folder.
    if len(sys.argv) > 1:
        for arg in sys.argv[1:]:
            convert_file(os.path.abspath(arg))
    else:
        choice = input("Do you want to convert Excel to CSV or CSV to Excel? (Enter 'E' or 'C'): ").strip().upper()
        if choice == 'E':
            convert_all(SCRIPT_DIR, ('.xlsx', '.xls'), excel_to_csv, '.csv')
        elif choice == 'C':
            convert_all(SCRIPT_DIR, ('.csv',), csv_to_excel, '.xlsx')
        else:
            print("Invalid choice. Please enter 'E' for Excel to CSV or 'C' for CSV to Excel.")
