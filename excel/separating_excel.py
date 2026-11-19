"""
@title        Excel splitter
@version      0.1.0
@author       La Gia Huy
@since        2026-04-06
@updated      2026-04-06
@engine       Python 3
@target       Windows; openpyxl, Tkinter
@about        Splits every .xlsx in a chosen folder into three files (<name>_part1..3.xlsx), each with the header row.
"""

import os
import sys
from openpyxl import load_workbook, Workbook

# -----------------------------
# GUI FOLDER PICKER
# -----------------------------
try:
    import tkinter as tk
    from tkinter import filedialog

    def select_folder(title):
        root = tk.Tk()
        root.withdraw()
        folder = filedialog.askdirectory(title=title)
        return folder

    USE_GUI = True
except:
    USE_GUI = False


# -----------------------------
# SELECT INPUT / OUTPUT
# -----------------------------
if USE_GUI:
    INPUT_FOLDER = select_folder("Select INPUT folder (Excel files)")
    OUTPUT_FOLDER = select_folder("Select OUTPUT folder")
else:
    # fallback (edit if needed)
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))
    INPUT_FOLDER = os.path.join(BASE_DIR, "input_excels")
    OUTPUT_FOLDER = os.path.join(BASE_DIR, "output_excels")

if not INPUT_FOLDER or not OUTPUT_FOLDER:
    print("No folder selected. Exiting.")
    sys.exit()

os.makedirs(OUTPUT_FOLDER, exist_ok=True)

print("INPUT:", INPUT_FOLDER)
print("OUTPUT:", OUTPUT_FOLDER)


# -----------------------------
# HELPER FUNCTIONS
# -----------------------------
def get_merged_row_groups(ws, col_letter="E"):
    """Extract merged row ranges from a specific column"""
    groups = []

    target_col = ws[col_letter + "1"].column

    for merged in ws.merged_cells.ranges:
        if merged.min_col == target_col:
            groups.append((merged.min_row, merged.max_row))

    groups.sort()
    return groups


def copy_rows(ws_src, ws_dest, start_row, end_row):
    """Copy rows (values only)"""
    for row in ws_src.iter_rows(min_row=start_row, max_row=end_row):
        ws_dest.append([cell.value for cell in row])


# -----------------------------
# CORE PROCESS
# -----------------------------
def process_file(filepath):
    try:
        wb = load_workbook(filepath)
        ws = wb.active

        max_row = ws.max_row
        filename = os.path.splitext(os.path.basename(filepath))[0]

        # Prepare 3 outputs
        outputs = []
        for i in range(3):
            new_wb = Workbook()
            new_ws = new_wb.active
            outputs.append((new_wb, new_ws))

            # Copy header
            copy_rows(ws, new_ws, 1, 1)

        # -------------------------
        # SPLIT LOGIC
        # -------------------------
        if max_row <= 51:
            ranges = [
                (2, min(19, max_row)),
                (20, min(32, max_row)),
                (33, min(51, max_row)),
            ]
        else:
            groups = get_merged_row_groups(ws)

            if len(groups) >= 3:
                total = len(groups)
                part = total // 3

                ranges = [
                    (groups[0][0], groups[part - 1][1]),
                    (groups[part][0], groups[2 * part - 1][1]),
                    (groups[2 * part][0], groups[-1][1]),
                ]
            else:
                print(f"[WARN] {filename}: Not enough merged groups, fallback.")
                ranges = [
                    (2, min(19, max_row)),
                    (20, min(32, max_row)),
                    (33, min(51, max_row)),
                ]

        # -------------------------
        # EXPORT
        # -------------------------
        for i, (start, end) in enumerate(ranges):
            if start > max_row:
                continue

            new_wb, new_ws = outputs[i]
            copy_rows(ws, new_ws, start, min(end, max_row))

            out_path = os.path.join(
                OUTPUT_FOLDER,
                f"{filename}_part{i+1}.xlsx"
            )
            new_wb.save(out_path)

        print(f"[OK] Processed: {filename}")

    except Exception as e:
        print(f"[ERROR] {filepath}: {e}")


# -----------------------------
# BATCH RUN
# -----------------------------
files = [f for f in os.listdir(INPUT_FOLDER) if f.endswith(".xlsx")]

if not files:
    print("No Excel files found.")
    sys.exit()

print(f"Found {len(files)} files.")

for file in files:
    process_file(os.path.join(INPUT_FOLDER, file))

print("Done.")