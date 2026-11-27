"""Application bootstrap."""
from __future__ import annotations

import os
import sys
from pathlib import Path

from PySide6.QtCore import QSettings, Qt, QTimer, QUrl
from PySide6.QtGui import QFont, QFontDatabase, QIcon
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuick import QQuickWindow
from PySide6.QtWidgets import QApplication

from . import __version__
from .backend import Backend
from .i18n import I18n
from .sound import SoundManager


def app_root() -> Path:
    if getattr(sys, "frozen", False):
        base = Path(getattr(sys, "_MEIPASS", Path(sys.executable).parent))
        # PyInstaller onedir (6.x+) places data files in _internal/
        internal = base / "_internal"
        if internal.is_dir():
            return internal
        return base
    return Path(__file__).resolve().parent.parent


def load_fonts(root: Path) -> str:
    font_dir = root / "assets" / "fonts"
    if font_dir.is_dir():
        for path in sorted(font_dir.glob("*.ttf")):
            QFontDatabase.addApplicationFont(str(path))
    preferred = "JetBrainsMono Nerd Font"
    families = set(QFontDatabase.families())
    if preferred in families:
        return preferred
    for family in families:
        if "JetBrainsMono" in family and "Nerd" in family:
            return family
    return QFont().family()


def main() -> int:
    QApplication.setOrganizationName("PDSTheme")
    QApplication.setApplicationName("PDSTheme")
    QApplication.setApplicationVersion(__version__)
    QApplication.setHighDpiScaleFactorRoundingPolicy(
        Qt.HighDpiScaleFactorRoundingPolicy.PassThrough
    )

    app = QApplication(sys.argv)
    app.setApplicationDisplayName("PDSTheme")
    app.setStyle("Fusion")
    app.setDesktopFileName("pds.theme")

    root = app_root()
    family = load_fonts(root)
    app.setFont(QFont(family, 10))

    icon = root / "assets" / "icon.svg"
    if icon.exists():
        app.setWindowIcon(QIcon(str(icon)))

    settings = QSettings("PDSTheme", "PDSTheme")
    lang = str(settings.value("lang", "en") or "en")
    if lang not in ("en", "ru"):
        lang = "en"

    i18n = I18n(root, lang)
    backend = Backend(root)
    sfx = SoundManager(root)

    engine = QQmlApplicationEngine()
    engine.addImportPath(str(root / "qml"))
    engine.addImportPath("qrc:/")
    engine.rootContext().setContextProperty("backend", backend)
    engine.rootContext().setContextProperty("i18n", i18n)
    engine.rootContext().setContextProperty("sfx", sfx)
    engine.load(QUrl.fromLocalFile(str(root / "qml" / "Main.qml")))

    if not engine.rootObjects():
        print("PDSTheme: failed to create the QML window.", file=sys.stderr)
        return 1

    if os.environ.get("PDS_SMOKE_TEST"):
        QTimer.singleShot(1800, app.quit)

    i18n.languageChanged.connect(
        lambda: (settings.setValue("lang", i18n.lang), settings.sync())
    )
    app.aboutToQuit.connect(backend.save_settings)

    screenshot = os.environ.get("PDS_SCREENSHOT")
    if screenshot:
        window = engine.rootObjects()[0]
        page = os.environ.get("PDS_PAGE")
        if page is not None:
            try:
                window.setProperty("currentPage", max(0, min(5, int(page))))
            except (TypeError, ValueError):
                pass

        def capture() -> None:
            try:
                if hasattr(window, "grabWindow"):
                    image = window.grabWindow()
                elif hasattr(QQuickWindow, "grabWindow"):
                    image = QQuickWindow.grabWindow(window)
                else:
                    image = QQuickWindow.grabWindow(window)
                image.save(screenshot)
            finally:
                app.quit()

        QTimer.singleShot(2600, capture)

    return app.exec()
