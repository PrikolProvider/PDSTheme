"""Tiny sound-effect manager for the UI (QtMultimedia, gracefully optional)."""
from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import Property, QObject, QSettings, QUrl, Signal, Slot

try:  # QtMultimedia ships with PySide6-Addons; degrade silently when absent
    from PySide6.QtMultimedia import QSoundEffect

    _QTMM = True
except Exception:  # pragma: no cover - optional runtime dependency
    _QTMM = False

SOUNDS = {
    "click": 0.45,
    "nav": 0.40,
    "toggle_on": 0.50,
    "toggle_off": 0.45,
    "select": 0.40,
    "success": 0.55,
    "error": 0.55,
    "swoosh": 0.30,
    "tick": 0.25,
    "magic": 0.55,
    "startup": 0.50,
}


class SoundManager(QObject):
    """Preloads a small set of short UI sounds and plays them on demand."""

    enabledChanged = Signal()

    def __init__(self, base_dir: Path, parent=None):
        super().__init__(parent)
        self._settings = QSettings("PDSTheme", "PDSTheme")
        self._enabled = self._settings.value("sound", True, type=bool) if hasattr(self._settings, "value") else True
        self._effects: dict[str, object] = {}
        if _QTMM:
            sound_dir = Path(base_dir) / "assets" / "sounds"
            for name, volume in SOUNDS.items():
                path = sound_dir / f"{name}.wav"
                if not path.is_file():
                    continue
                effect = QSoundEffect(self)
                effect.setSource(QUrl.fromLocalFile(str(path)))
                effect.setVolume(volume)
                self._effects[name] = effect

    # ---------------------------------------------------------------- props
    @Property(bool, notify=enabledChanged)
    def enabled(self) -> bool:
        return self._enabled

    @enabled.setter
    def enabled(self, value: bool) -> None:
        value = bool(value)
        if value == self._enabled:
            return
        self._enabled = value
        self._settings.setValue("sound", value)
        self._settings.sync()
        self.enabledChanged.emit()

    # ------------------------------------------------------------------ api
    @Slot(str)
    def play(self, name: str) -> None:
        if not self._enabled or not _QTMM:
            return
        effect = self._effects.get(name)
        if effect is None:
            return
        try:
            effect.play()
        except RuntimeError:
            pass

    @Slot()
    def ping(self) -> None:
        """Convenience slot for quick tests from QML."""
        self.play("click")
