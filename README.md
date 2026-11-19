# utils

Small helpers that don't need a project of their own. Each subfolder has its own README.

## 💡 Motivation

Some jobs come up often but are too small for their own project: converting a CSV so Excel shows Danish/German characters correctly, splitting a spreadsheet, sorting a messy download folder, or zipping a set of folders. This repo keeps those helpers in one place so they don't get lost or rewritten.

## 🚀 Quick Start

Pick the folder you need and follow its README:

- [`excel/`](excel/README.md): needs Python 3. Double-click `convert_excel_csv_GUI.bat` to convert a file.
- [`windows/`](windows/README.md): no install. Double-click the script you need, but read the warnings first: some of them delete files without asking.

## 📖 Usage

| Folder | What's in it |
|---|---|
| [`excel/`](excel/README.md) | Excel ↔ CSV converter (GUI and command line) and an Excel splitter. Python. |
| [`windows/`](windows/README.md) | Sort files by extension, clean temp/screenshots, zip every subfolder. Batch/PowerShell. |

New one-off helpers go in a new subfolder here, with a README.

## 🤝 Contributing

### Clone the repo

```bash
git clone https://github.com/huyla1903/utils.git
cd utils
```

`windows/SortFiles.bat` expects the repo at `%OneDriveCommercial%\Projects\utils`. See [windows/README.md](windows/README.md).

### Run it locally

There is no build step. See the Quick Start in each subfolder's README.

### Test your changes

There are no automated tests. Each subfolder's README describes a manual check. Test the Windows scripts only on a throwaway copy folder, never on real data.

### Submit a pull request

If you'd like to contribute, please fork the repository and open a pull request to the `main` branch.
