"""
@title        Excel / CSV converter (GUI)
@version      0.1.0
@author       La Gia Huy
@since        2026-10-28
@updated      2026-10-28
@engine       Python 3
@target       Windows; pandas, openpyxl, Tkinter
@about        Opens a file dialog and converts the picked .xlsx/.xls to CSV, or .csv to .xlsx.
"""

import os
import tkinter as tk
from tkinter import filedialog, messagebox
import pandas as pd

from convert_excel_csv import read_csv, write_excel


def excel_to_csv(file_path):
    """Convert an Excel file to a CSV file."""
    try:
        save_path = filedialog.asksaveasfilename(
            defaultextension=".csv", filetypes=[("CSV files", "*.csv")],
            initialdir=os.path.dirname(file_path),
            initialfile=os.path.splitext(os.path.basename(file_path))[0] + ".csv")
        if not save_path:
            return
        df = pd.read_excel(file_path, dtype=str, keep_default_na=False)
        df.to_csv(save_path, index=False, encoding='utf-8-sig')
        messagebox.showinfo("Success", f"Successfully converted '{file_path}' to '{save_path}'.")
    except Exception as e:
        messagebox.showerror("Error", f"Error converting Excel to CSV: {e}")


def csv_to_excel(file_path):
    """Convert a CSV file to an Excel file."""
    try:
        save_path = filedialog.asksaveasfilename(
            defaultextension=".xlsx", filetypes=[("Excel files", "*.xlsx")],
            initialdir=os.path.dirname(file_path),
            initialfile=os.path.splitext(os.path.basename(file_path))[0] + ".xlsx")
        if not save_path:
            return
        write_excel(read_csv(file_path), save_path)
        messagebox.showinfo("Success", f"Successfully converted '{file_path}' to '{save_path}'.")
    except Exception as e:
        messagebox.showerror("Error", f"Error converting CSV to Excel: {e}")


def select_file():
    """Open a file dialog to select a file and perform the matching conversion."""
    file_path = filedialog.askopenfilename(
        filetypes=[("Excel or CSV", "*.xlsx *.xls *.csv"), ("Excel files", "*.xlsx *.xls"), ("CSV files", "*.csv")])
    if not file_path:
        return

    ext = os.path.splitext(file_path)[1].lower()
    if ext in ('.xlsx', '.xls'):
        excel_to_csv(file_path)
    elif ext == '.csv':
        csv_to_excel(file_path)
    else:
        messagebox.showerror("Error", "Unsupported file type. Please select an Excel or CSV file.")


root = tk.Tk()
root.title("Excel/CSV Converter")

select_button = tk.Button(root, text="Select File to Convert", command=select_file, padx=10, pady=5)
select_button.pack(padx=40, pady=20)

root.mainloop()
