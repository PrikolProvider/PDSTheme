# -*- mode: python ; coding: utf-8 -*-
"""PyInstaller recipe for the portable (onedir) PDSTheme build."""

import sys
from pathlib import Path

from PyInstaller.utils.hooks import collect_submodules

APP_ROOT = Path(SPECPATH).resolve()  # noqa: F821 — injected by PyInstaller


def hidden_qt_modules() -> list[str]:
    modules: list[str] = []
    for package in (
        "PySide6.QtCore",
        "PySide6.QtGui",
        "PySide6.QtQml",
        "PySide6.QtQuick",
        "PySide6.QtMultimedia",
    ):
        modules += collect_submodules(package)
    return modules


# Qt ships a lot of optional QML modules that PDSTheme never imports. The
# PySide6 hook bundles all of them by default, which adds hundreds of MB
# (WebEngine alone is ~200 MB), so drop the unused ones explicitly.
EXCLUDED_BINARIES = (
    "PySide6/Qt/lib/libQt6WebEngine",
    "PySide6/Qt/lib/libQt6Pdf",
    "PySide6/Qt/lib/libQt6Quick3D",
    "PySide6/Qt/lib/libQt63D",
    "PySide6/Qt/lib/libQt6Charts",
    "PySide6/Qt/lib/libQt6DataVisualization",
    "PySide6/Qt/lib/libQt6Graphs",
    "PySide6/Qt/lib/libQt6Designer",
    "PySide6/Qt/lib/libQt6Help",
    "PySide6/Qt/lib/libQt6UiTools",
    "PySide6/Qt/lib/libQt6Test",
    "PySide6/Qt/lib/libQt6Sql",
    "PySide6/Qt/plugins/designer",
    "PySide6/Qt/plugins/sqldrivers",
)
EXCLUDED_DATAS = (
    "PySide6/Qt/qml/QtWebEngine/",
    "PySide6/Qt/qml/QtPdf/",
    "PySide6/Qt/qml/QtQuick3D",
    "PySide6/Qt/qml/QtCharts/",
    "PySide6/Qt/qml/QtDataVisualization/",
    "PySide6/Qt/qml/QtGraphs/",
    "PySide6/Qt/qml/Qt3D/",
)


def drop_qt_bloat(entries):
    """Remove unused Qt modules from an Analysis TOC list."""
    result = []
    for entry in entries:
        # TOC entries are (dest, source, ...). Depending on the entry type the
        # destination may already be flattened (e.g. libQt63DCore.so.6), so
        # check both sides before deciding.
        names = [str(part).replace("\\", "/") for part in entry[:2]]
        if any(
            name.startswith(EXCLUDED_BINARIES) or name.startswith(EXCLUDED_DATAS)
            for name in names
        ):
            continue
        result.append(entry)
    return result


a = Analysis(  # noqa: F821
    [str(APP_ROOT / "run.py")],
    pathex=[str(APP_ROOT)],
    binaries=[],
    datas=[
        (str(APP_ROOT / "qml"), "qml"),
        (str(APP_ROOT / "i18n"), "i18n"),
        (str(APP_ROOT / "assets" / "fonts"), "assets/fonts"),
        (str(APP_ROOT / "assets" / "sounds"), "assets/sounds"),
        (str(APP_ROOT / "assets" / "icon.svg"), "assets"),
    ],
    hiddenimports=hidden_qt_modules(),
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=0,
)

a.binaries = drop_qt_bloat(a.binaries)
a.datas = drop_qt_bloat(a.datas)

pyz = PYZ(a.pure)  # noqa: F821

exe_icon = None
if sys.platform == "win32":
    icon = APP_ROOT / "packaging" / "icon.ico"
    if icon.exists():
        exe_icon = str(icon)

exe = EXE(  # noqa: F821
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name="PDSTheme",
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon=exe_icon,
)

coll = COLLECT(  # noqa: F821
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    upx_exclude=[],
    name="PDSTheme",
)
