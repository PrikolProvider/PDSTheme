"""Translation catalogue loader exposed to QML."""
from __future__ import annotations

import json
from pathlib import Path

from PySide6.QtCore import Property, QObject, Signal, Slot

SUPPORTED = ("en", "ru")


class I18n(QObject):
    languageChanged = Signal()
    revisionChanged = Signal()

    def __init__(self, base_dir: Path, lang: str = "en", parent=None):
        super().__init__(parent)
        self._dir = Path(base_dir) / "i18n"
        self._lang = lang if lang in SUPPORTED else "en"
        self._fallback: dict[str, str] = {}
        self._data: dict[str, str] = {}
        self._revision = 0
        self._load("en", self._fallback)
        self._load(self._lang, self._data)

    # ------------------------------------------------------------------ io
    def _load(self, lang: str, target: dict[str, str]) -> None:
        path = self._dir / f"{lang}.json"
        try:
            with path.open("r", encoding="utf-8") as fh:
                data = json.load(fh)
            if isinstance(data, dict):
                target.update({str(k): str(v) for k, v in data.items()})
        except (OSError, ValueError):
            pass

    # ------------------------------------------------------------ properties
    @Property(str, notify=languageChanged)
    def lang(self) -> str:
        return self._lang

    @Property(int, notify=revisionChanged)
    def revision(self) -> int:
        return self._revision

    # ----------------------------------------------------------------- api
    @Slot(str, result=str)
    def text(self, key: str) -> str:
        return self._data.get(key) or self._fallback.get(key) or key

    def t(self, key: str) -> str:
        return self.text(key)

    @Slot(str)
    def setLang(self, lang: str) -> None:
        if lang not in SUPPORTED or lang == self._lang:
            return
        self._lang = lang
        self._data = {}
        self._load(lang, self._data)
        self._revision += 1
        self.revisionChanged.emit()
        self.languageChanged.emit()
