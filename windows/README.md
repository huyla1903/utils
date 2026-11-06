# windows

Small Windows helpers. Double-click to run.

| Script | What it does |
|---|---|
| `SortFiles.bat` + `SortFiles.ps1` | Copy **only the `.bat`** into any folder and double-click it. Files are moved into subfolders named after their extension (`wav\song.wav`); numbered image sequences get their own subfolder (`exr\abc\abc_000.exr`). It asks for **Root** (only loose files) or **All** (also files in subfolders; subfolders that end up empty are deleted). The `.bat` runs the `.ps1` from `%OneDriveCommercial%\Projects\utils\windows\`, so keep the `.ps1` there. Copies of the `.bat` made before 2026-11-06 point to the old `Projects\windows\` path; replace them with the current one. Options: `-Mode Root|All`, `-Yes`, `-Path <folder>`. |
| `zip_all_folder.cmd` | Run inside a folder: zips every subfolder into `<name>.zip` with 7-Zip (`C:\Program Files\7-Zip\7z.exe`). |
| `cleanScreenshots.bat` | ⚠️ Deletes **everything** in `%USERPROFILE%\Pictures\Screenshots` without asking. |
| `cleanTemp.bat` | ⚠️ Deletes your `%TEMP%` folder and **empties the Recycle Bin**, without asking. Close open apps first: files in use are skipped. |
