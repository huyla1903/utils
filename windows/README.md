# windows

Small Windows helpers. Double-click to run.

## 💡 Motivation

Download and render folders fill up with mixed files and image sequences, and screenshots and temp files pile up. Sorting, zipping and cleaning them by hand is slow and repetitive. These scripts do each job with a double-click.

## 🚀 Quick Start

No install is needed: the scripts use Windows' own `cmd` and PowerShell. `zip_all_folder.cmd` also needs [7-Zip](https://www.7-zip.org/) in `C:\Program Files\7-Zip\`.

To sort a folder by file type, copy `SortFiles.bat` into it and double-click it. It shows what it will move and asks before doing anything.

> ⚠️ `cleanScreenshots.bat` and `cleanTemp.bat` delete files **without asking**. Read the table below before running them.

## 📖 Usage

| Script | What it does |
|---|---|
| `SortFiles.bat` + `SortFiles.ps1` | Copy **only the `.bat`** into any folder and double-click it. Files are moved into subfolders named after their extension (`wav\song.wav`); numbered image sequences get their own subfolder (`exr\abc\abc_000.exr`). It asks for **Root** (only loose files) or **All** (also files in subfolders; subfolders that end up empty are deleted). The `.bat` runs the `.ps1` from `%OneDriveCommercial%\Projects\utils\windows\`, so keep the `.ps1` there. Copies of the `.bat` made before 2026-11-06 point to the old `Projects\windows\` path; replace them with the current one. Options: `-Mode Root\|All`, `-Yes`, `-Path <folder>`. |
| `zip_all_folder.cmd` | Run inside a folder: zips every subfolder into `<name>.zip` with 7-Zip (`C:\Program Files\7-Zip\7z.exe`). |
| `cleanScreenshots.bat` | ⚠️ Deletes **everything** in `%USERPROFILE%\Pictures\Screenshots` without asking. |
| `cleanTemp.bat` | ⚠️ Deletes your `%TEMP%` folder and **empties the Recycle Bin**, without asking. Close open apps first: files in use are skipped. |

### SortFiles details

- Before moving, it prints a summary (files per destination folder, sequences found) and asks `Proceed? (Y/N)`. `-Yes` skips the prompts.
- A file whose name already exists in the destination is saved as `name (1).ext`, `name (2).ext`, … instead of overwriting.
- `Thumbs.db`, `desktop.ini` and `.DS_Store` are deleted, not sorted.
- Names ending in a size like `9x16` or `1080x1920` aren't treated as frame numbers.
- Running the `.ps1` directly (without `-Path`) sorts the folder the `.ps1` is in.

Example from PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\SortFiles.ps1 -Path "D:\Downloads" -Mode Root
```

## 🤝 Contributing

### Clone the repo

This folder is part of the [utils](../README.md) repo:

```bash
git clone https://github.com/huyla1903/utils.git
cd utils/windows
```

`SortFiles.bat` only finds the `.ps1` at `%OneDriveCommercial%\Projects\utils\windows\`. If your clone is elsewhere, run the `.ps1` directly with `-Path` while developing.

### Run it locally

There is no build step. Run the scripts by double-clicking them, or from a terminal. Only ever point them at a throwaway folder while developing (see below).

### Test your changes

There are no automated tests. Most of these scripts move or delete files, so **test only on a throwaway copy folder, never on real data**:

1. Make a test folder, e.g. `C:\Temp\utils-test`, and fill it with dummy files (a few extensions, a numbered sequence like `abc_000.png`…`abc_003.png`, a file named `clip_1080x1920.png`, a subfolder with files, and a `Thumbs.db`).
2. **SortFiles:** run `powershell -NoProfile -ExecutionPolicy Bypass -File .\SortFiles.ps1 -Path "C:\Temp\utils-test"`, check the summary, answer `Y`, and check the result. Recreate the folder and repeat for both **Root** and **All** modes.
3. **zip_all_folder.cmd:** copy it into the test folder, run it there, and open the `.zip` files.
4. **cleanScreenshots.bat:** copy it to the test folder and, **in the copy**, change `target` to a dummy folder inside `C:\Temp\utils-test`. Run the copy and check that only that dummy folder was emptied.
5. **cleanTemp.bat:** copy it to the test folder and, **in the copy**, comment out the `Clear-RecycleBin` line (`rem powershell ...`) so your real Recycle Bin isn't emptied. Then open `cmd`, run `set TEMP=C:\Temp\utils-test\fake-temp` and run the copy from that same window. Check that only `fake-temp` was deleted and recreated.

Delete the test folder when you're done.

### Submit a pull request

If you'd like to contribute, please fork the repository and open a pull request to the `main` branch.
