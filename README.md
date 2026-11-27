<p align="center">
  <img src="docs/banner.png" alt="PDSTheme — Discord theme studio" width="100%">
</p>

<h1 align="center">PDSTheme</h1>

<p align="center">
  <b>Design Discord themes visually. Preview live. Export clean CSS.</b><br>
  A friendly desktop studio for Vencord &amp; Vesktop — no CSS expertise required.
</p>

<p align="center">
  <a href="https://github.com/PrikolProvider/PDSTheme/releases/latest"><img src="https://img.shields.io/github/v/release/PrikolProvider/PDSTheme?style=flat-square&color=fab387&label=release" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/platform-Windows%20%7C%20Linux-2dd4bf?style=flat-square" alt="Windows and Linux">
  <img src="https://img.shields.io/badge/python-3.10%2B-3776ab?style=flat-square&logo=python&logoColor=white" alt="Python 3.10+">
  <img src="https://img.shields.io/badge/Qt-6-41cd52?style=flat-square&logo=qt&logoColor=white" alt="Qt 6">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-a3e635?style=flat-square" alt="MIT License"></a>
</p>

<p align="center">
  <b>English</b> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <a href="https://github.com/PrikolProvider/PDSTheme/releases/latest"><img src="https://img.shields.io/badge/⬇_Download_for_Windows_%26_Linux-fab387?style=for-the-badge&logoColor=1b1b1f" alt="Download"></a>
</p>

---

## ✨ What is PDSTheme?

**PDSTheme** is a visual theme studio for Discord clients powered by **Vencord** and **Vesktop**. Instead of hand-writing hundreds of lines of CSS, you tune colors, typography, spacing, backgrounds and effects in a real desktop app — and watch the result update in a live Discord preview.

When it looks right, export a ready-to-use `theme.css`, drop it into your themes folder, and enable it in Discord. That's it.

> **Local-first by design.** No account, no telemetry, no network calls. Your themes and project files stay on your machine.

---

## 📸 Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/general.png" alt="General editor"></td>
    <td width="50%"><img src="docs/screenshots/background.png" alt="Background editor"></td>
  </tr>
  <tr>
    <td align="center"><sub><b>General</b> — presets, palette and project controls</sub></td>
    <td align="center"><sub><b>Background</b> — gradients, images and blur</sub></td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/shapes.png" alt="Shapes editor" width="92%"><br>
  <sub><b>Shapes</b> — radius, spacing and panel geometry with a live preview</sub>
</p>

---

## 🚀 Features

| | Feature | What it does |
|---|---|---|
| 🎛️ | **6 visual editors** | General, Typography, Colors, Background, Shapes and Effects — every corner of the theme. |
| 👁️ | **Live Discord preview** | Full and compact layouts, resizable, updates as you type. |
| 🎨 | **8 curated presets** | Midnight Tide, Ember, Cyber Lime, Sakura Night, Glacier, Mono, Forest and Amber Noir. |
| 🎲 | **Smart randomizer** | Generates harmonious palettes and effects instead of chaotic colors. |
| 📤 | **One-click export** | Copy the CSS or save a ready `theme.css` for Vencord / Vesktop. |
| 💾 | **Project files** | Save and reopen your work as a portable `.pds.json` file. |
| 🖼️ | **Background images** | Embed an image directly into the exported CSS — no broken links. |
| 🧩 | **Custom CSS** | Add your own rules on top of the generated theme. |
| 🌍 | **English & Russian UI** | Switch languages instantly from the sidebar. |
| 🔊 | **Optional sound feedback** | Subtle UI sounds, mutable at any time. |
| ⌨️ | **Keyboard-first** | `Ctrl+E` export, `Ctrl+R` randomize, `Ctrl+P` toggle preview. |
| 📦 | **Portable builds** | Windows `.exe`, AppImage, tarball, and native packages for major distros. |

---

## 📥 Download & install

Grab everything from the **[latest release](https://github.com/PrikolProvider/PDSTheme/releases/latest)**.

| Platform | File | Notes |
|---|---|---|
| **Windows 10/11 · x64** | `PDSTheme-1.8.0-windows-x64.exe` | Single portable executable. No installer needed. |
| **Linux · any distro** | `PDSTheme-1.8.0-linux-x86_64.AppImage` | One file, no installation. |
| **Linux · portable** | `PDSTheme-1.8.0-linux-x86_64.tar.xz` | Unpack anywhere and run. |
| **Debian / Ubuntu** | `PDSTheme-1.8.0-linux-amd64.deb` | Installs to `/opt/pdstheme` + `pdstheme` command. |
| **Fedora / RHEL / openSUSE** | `PDSTheme-1.8.0-linux-x86_64.rpm` | Installs to `/opt/pdstheme` + `pdstheme` command. |
| **Arch / Manjaro** | `PDSTheme-1.8.0-linux-x86_64.pkg.tar.zst` | Native pacman package. |
| **Alpine** | `PDSTheme-1.8.0-linux-x86_64.apk` | Native apk package. |

All builds target **x86_64** and require a desktop with **glibc 2.35+** (Ubuntu 22.04 or newer). Checksums are in `SHA256SUMS.txt`.

### Windows

1. Download `PDSTheme-1.8.0-windows-x64.exe`.
2. Run it. If SmartScreen appears, choose **More info → Run anyway**.
3. Optionally pin it to the taskbar — the app is fully portable.

### Linux — AppImage

```bash
chmod +x PDSTheme-1.8.0-linux-x86_64.AppImage
./PDSTheme-1.8.0-linux-x86_64.AppImage
```

If FUSE is unavailable, run it unpacked:

```bash
./PDSTheme-1.8.0-linux-x86_64.AppImage --appimage-extract-and-run
```

### Linux — portable tarball

```bash
tar -xJf PDSTheme-1.8.0-linux-x86_64.tar.xz
cd PDSTheme
./PDSTheme
```

### Linux — native packages

```bash
# Debian / Ubuntu
sudo apt install ./PDSTheme-1.8.0-linux-amd64.deb

# Fedora
sudo dnf install ./PDSTheme-1.8.0-linux-x86_64.rpm
# openSUSE
sudo zypper install ./PDSTheme-1.8.0-linux-x86_64.rpm

# Arch / Manjaro
sudo pacman -U ./PDSTheme-1.8.0-linux-x86_64.pkg.tar.zst

# Alpine
sudo apk add --allow-untrusted ./PDSTheme-1.8.0-linux-x86_64.apk
```

Then launch **PDSTheme** from your app menu or run `pdstheme`.

---

## 🎨 Quick start

1. **Pick a starting point.** Choose one of the 8 presets, or hit the dice for a random theme.
2. **Make it yours.** Walk through the six editor pages — colors, fonts, spacing, background, shapes and effects.
3. **Preview in context.** Switch between full and compact Discord layouts and resize the preview panel.
4. **Export.** Press `Ctrl+E`, then **Save .css file** (or copy the CSS).
5. **Apply it.** Put the file in your client's themes folder and enable it in settings.

### Where to put the exported theme

| Client | Windows | Linux |
|---|---|---|
| **Vencord** | `%APPDATA%\Vencord\themes\` | `~/.config/Vencord/themes/` |
| **Vesktop** | `%APPDATA%\vesktop\themes\` | `~/.config/vesktop/themes/` |

Then open **Settings → Themes** in Vencord or Vesktop, refresh the list and toggle your theme on. The exact folder is also shown inside the export dialog.

> **Tip:** keep the `.pds.json` project file next to the exported CSS. You can reopen it later, tweak a few values and export again — no starting from scratch.

---

## ⌨️ Shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl+E` | Open the CSS export dialog |
| `Ctrl+R` | Randomize the current theme |
| `Ctrl+P` | Show / hide the preview panel |

---

## 🛠️ Build from source

### Requirements

- Python **3.10+**
- A desktop session (Windows, Linux/X11 or Wayland)
- Linux only: common Qt runtime libraries (`libxkbcommon`, `libGL`, `fontconfig`, `libdbus`)

### Run the app

```bash
git clone https://github.com/PrikolProvider/PDSTheme.git
cd PDSTheme

python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate

pip install -r requirements.txt
python run.py
```

### Build a standalone bundle

```bash
pip install pyinstaller

# Linux / macOS-style onedir bundle
python -m PyInstaller --noconfirm --clean PDSTheme.spec

# Windows single-file executable
python -m PyInstaller --noconfirm --clean packaging/PDSTheme-onefile.spec
```

The output lands in `build/dist/`.

### Package for Linux

```bash
VERSION=1.8.0 packaging/build-linux.sh
```

This produces the tarball, `.deb`, `.rpm`, `.pkg.tar.zst` and `.apk` in `build/release/`. If `appimagetool` is on `PATH`, an AppImage is built too. Packaging is powered by [nfpm](https://nfpm.goreleaser.com/).

Releases are built automatically by GitHub Actions when a `v*` tag is pushed — see [`.github/workflows/build.yml`](.github/workflows/build.yml).

---

## 🗂️ Project structure

```
PDSTheme/
├── run.py                  # Launcher
├── pds/                    # Python backend
│   ├── app.py              # Qt application bootstrap
│   ├── backend.py          # State, preview, import/export
│   ├── cssgen.py           # Discord CSS generator
│   ├── presets.py          # Built-in themes
│   ├── i18n.py             # Translation loader
│   └── sound.py            # UI sound effects
├── qml/                    # Qt Quick interface
│   ├── Main.qml            # Window, dialogs, shortcuts
│   ├── Sidebar.qml
│   ├── PreviewPanel.qml
│   ├── pages/              # General, Typography, Colors, …
│   └── components/         # Reusable controls
├── i18n/                   # en.json, ru.json
├── assets/                 # Icon, fonts, sounds
├── packaging/              # Specs, desktop entry, icons, nfpm
├── docs/                   # Banner and screenshots
└── .github/workflows/      # CI: Windows + Linux releases
```

### Tech stack

- **Python 3** + **PySide6 / Qt 6** with a QML interface
- **PyInstaller** for portable Windows and Linux builds
- **nfpm** + **AppImage** for native Linux packaging
- **GitHub Actions** for reproducible tagged releases

---

## ❓ Troubleshooting

<details>
<summary><b>The AppImage does not start</b></summary>

Your system may be missing FUSE. Install `libfuse2` (Debian/Ubuntu) or run the AppImage with `--appimage-extract-and-run`.
</details>

<details>
<summary><b>Windows shows “Unknown publisher”</b></summary>

The executable is not code-signed. Click **More info → Run anyway**. You can verify the download against `SHA256SUMS.txt`.
</details>

<details>
<summary><b>The theme looks partially unstyled after a Discord update</b></summary>

Discord changes its internal class names from time to time. Update PDSTheme, re-export the theme, or add a small override in the **Custom CSS** field.
</details>

<details>
<summary><b>My exported background image is missing</b></summary>

Keep **Embed background image** enabled before exporting. PDSTheme then writes the image as a data URI inside the CSS, so the theme stays self-contained.
</details>

<details>
<summary><b>Where are my projects stored?</b></summary>

Wherever you save them. PDSTheme never uploads anything; use **Save project** to create a `.pds.json` file you can move between machines.
</details>

---

## 🤝 Contributing

Ideas, bug reports and pull requests are welcome!

1. Fork the repository and create a feature branch.
2. Keep the existing code style and test your change with `python run.py`.
3. Open a pull request describing **what** changed and **why**.

If you are unsure where to start, open an issue — feedback on presets, translations and Discord CSS compatibility is especially useful.

---

## 📄 License

Released under the [MIT License](LICENSE). You are free to use, modify and share PDSTheme, including in commercial projects.

The bundled **JetBrains Mono Nerd Font** is distributed under the [SIL Open Font License 1.1](https://github.com/ryanoasis/nerd-fonts/blob/master/LICENSE).

---

<p align="center">
  <sub>Made with Qt 6, PySide6 and a lot of CSS by <a href="https://github.com/PrikolProvider">PrikolProvider</a>.</sub><br><br>
  <a href="https://github.com/PrikolProvider/PDSTheme/stargazers"><img src="https://img.shields.io/github/stars/PrikolProvider/PDSTheme?style=social" alt="Star PDSTheme"></a>
</p>
