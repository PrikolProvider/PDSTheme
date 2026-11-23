# PDSTheme

A desktop app that helps you create Discord CSS themes for Vesktop and Vencord.

- Design themes visually with all colors, typography, background (solid / gradient / image),
  shapes, and a live Discord preview of your theme.
- Export a ready-to-use `.css` theme file for Vesktop or Vencord.
- Save and load projects as `.pds.json`.
- English and Russian UI.

## Run from source

```bash
python -m venv .venv-pds
.venv-pds/bin/pip install -r requirements.txt
QT_QPA_PLATFORM=offscreen .venv-pds/bin/python run.py
```

## Build

```bash
# Linux executable
./build_linux.sh

# Windows executable (open in PowerShell)
build_windows.bat
```

## GitHub Actions

The `.github/workflows/build.yml` workflow builds the Linux executable on `ubuntu-latest`
and the Windows `.exe` on `windows-latest`.
