"""Application state, persistence and export logic."""
from __future__ import annotations

import colorsys
import json
import os
import random
import re
from pathlib import Path

from PySide6.QtCore import Property, QObject, QSettings, QTimer, QUrl, Signal, Slot
from PySide6.QtGui import QGuiApplication

from .cssgen import build_css, derive, qt_color
from .presets import PRESETS, preset as get_preset
from .utils import hsl_hex, norm_hex

COLOR_KEYS = {
    "accent",
    "bgPrimary",
    "bgSecondary",
    "bgTertiary",
    "textColor",
    "mutedColor",
    "bgColor",
    "gradColor1",
    "gradColor2",
}

RANGES = {
    "baseSize": (10, 24),
    "messageSize": (10, 28),
    "fontWeight": (300, 700),
    "letterSpacing": (-1.0, 2.0),
    "surfaceOpacity": (20, 100),
    "gradAngle": (0, 360),
    "imageBlur": (0, 40),
    "imageBrightness": (20, 150),
    "radius": (0, 28),
    "glassBlur": (0, 32),
}

ENUMS = {
    "bgType": {"solid", "gradient", "image"},
    "imageFit": {"cover", "contain", "stretch"},
    "buttonStyle": {"filled", "soft", "outline", "glass"},
    "avatarShape": {"circle", "squircle", "square"},
    "messageStyle": {"flat", "bubble"},
    "scrollbarStyle": {"accent", "minimal", "hidden"},
    "animationSpeed": {"fast", "normal", "slow"},
}

SCHEMA: dict[str, tuple[type, object]] = {
    "themeName": (str, "Midnight Tide"),
    "themeDescription": (str, "A calm, deep-sea theme with a teal glow."),
    "themeAuthor": (str, ""),
    "themeVersion": (str, "1.0.0"),
    # typography
    "fontFamily": (str, "JetBrainsMono Nerd Font"),
    "codeFont": (str, "JetBrainsMono Nerd Font"),
    "baseSize": (int, 15),
    "messageSize": (int, 16),
    "fontWeight": (int, 500),
    "letterSpacing": (float, 0.0),
    # colours
    "accent": (str, "#2dd4bf"),
    "bgPrimary": (str, "#102028"),
    "bgSecondary": (str, "#0b1820"),
    "bgTertiary": (str, "#071117"),
    "textColor": (str, "#e8f3f5"),
    "mutedColor": (str, "#8fa9b3"),
    "surfaceOpacity": (int, 86),
    # background
    "bgType": (str, "gradient"),
    "bgColor": (str, "#071018"),
    "gradColor1": (str, "#0c2b2c"),
    "gradColor2": (str, "#071018"),
    "gradAngle": (int, 135),
    "bgImage": (str, ""),
    "imageBlur": (int, 12),
    "imageBrightness": (int, 80),
    "imageFit": (str, "cover"),
    "embedImage": (bool, True),
    # shape
    "radius": (int, 14),
    "buttonStyle": (str, "filled"),
    "avatarShape": (str, "circle"),
    "messageStyle": (str, "flat"),
    "scrollbarStyle": (str, "accent"),
    # effects
    "glassBlur": (int, 14),
    "hoverAnimations": (bool, True),
    "animationSpeed": (str, "normal"),
    "accentGlow": (bool, True),
    "customCss": (str, ""),
}

DEFAULTS = {k: v[1] for k, v in SCHEMA.items()}

FONT_FAMILIES = [
    "JetBrainsMono Nerd Font",
    "JetBrainsMonoNL Nerd Font",
    "JetBrainsMono Nerd Font Mono",
    "Iosevka Nerd Font",
    "FiraCode Nerd Font",
    "Hack Nerd Font",
    "CaskaydiaCove Nerd Font",
    "UbuntuSans Nerd Font",
    "Roboto",
    "Inter",
    "Noto Sans",
    "Montserrat",
    "Poppins",
    "Rubik",
    "Ubuntu",
    "DejaVu Sans",
    "gg sans",
]

BUTTON_STYLES = ("filled", "soft", "outline", "glass")

_CYRILLIC = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "e",
    "ж": "zh", "з": "z", "и": "i", "й": "y", "к": "k", "л": "l", "м": "m",
    "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u",
    "ф": "f", "х": "h", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "sch", "ъ": "",
    "ы": "y", "ь": "", "э": "e", "ю": "yu", "я": "ya",
}


def slugify(text: str) -> str:
    text = "".join(_CYRILLIC.get(ch, ch) for ch in str(text).lower())
    text = re.sub(r"[^a-z0-9]+", "-", text).strip("-")
    return text or "pds-theme"


class Backend(QObject):
    changed = Signal()
    cssChanged = Signal()
    toast = Signal(str, str)

    def __init__(self, base_dir: Path, parent=None):
        super().__init__(parent)
        self._base_dir = Path(base_dir)
        self._v = dict(DEFAULTS)
        self._settings = QSettings("PDSTheme", "PDSTheme")
        self._css_cache: str | None = None
        self._save_timer = QTimer(self)
        self._save_timer.setSingleShot(True)
        self._save_timer.setInterval(900)
        self._save_timer.timeout.connect(self.save_settings)
        self._css_timer = QTimer(self)
        self._css_timer.setSingleShot(True)
        self._css_timer.setInterval(300)
        self._css_timer.timeout.connect(self._emit_css_changed)
        self.changed.connect(self._save_timer.start)
        self.changed.connect(lambda: self._css_timer.start())
        self._load_settings()

    def _emit_css_changed(self) -> None:
        self._css_cache = None
        self.cssChanged.emit()

    @Slot(str, result=str)
    def get(self, key: str) -> str:
        return str(self._v.get(key, ""))

    # ------------------------------------------------------------------ state
    def state(self) -> dict:
        return dict(self._v)

    def _set(self, key: str, value, emit: bool = True) -> None:
        if key not in SCHEMA:
            return
        typ, default = SCHEMA[key]
        try:
            if typ is bool:
                if isinstance(value, str):
                    value = value.strip().lower() in ("1", "true", "yes", "on")
                else:
                    value = bool(value)
            elif typ is int:
                value = int(round(float(value)))
            elif typ is float:
                value = float(value)
            else:
                value = str(value)
        except (TypeError, ValueError):
            return

        if key in RANGES:
            lo, hi = RANGES[key]
            value = max(lo, min(hi, value))
        if key in COLOR_KEYS:
            value = norm_hex(value, default)
        if key in ENUMS and value not in ENUMS[key]:
            return
        if self._v.get(key) != value:
            self._v[key] = value
            if emit:
                self._css_cache = None
                self.changed.emit()

    def _apply(self, values: dict) -> None:
        for key, value in values.items():
            self._set(key, value, emit=False)
        self._css_cache = None
        self.changed.emit()

    # ------------------------------------------------------------- properties
    def _get(self, key):
        return self._v[key]

    def _prop(self, key):
        return self._v[key]

    themeName = Property(str, lambda s: s._v["themeName"], lambda s, v: s._set("themeName", v), notify=changed)
    themeDescription = Property(str, lambda s: s._v["themeDescription"], lambda s, v: s._set("themeDescription", v), notify=changed)
    themeAuthor = Property(str, lambda s: s._v["themeAuthor"], lambda s, v: s._set("themeAuthor", v), notify=changed)
    themeVersion = Property(str, lambda s: s._v["themeVersion"], lambda s, v: s._set("themeVersion", v), notify=changed)

    fontFamily = Property(str, lambda s: s._v["fontFamily"], lambda s, v: s._set("fontFamily", v), notify=changed)
    codeFont = Property(str, lambda s: s._v["codeFont"], lambda s, v: s._set("codeFont", v), notify=changed)
    baseSize = Property(int, lambda s: s._v["baseSize"], lambda s, v: s._set("baseSize", v), notify=changed)
    messageSize = Property(int, lambda s: s._v["messageSize"], lambda s, v: s._set("messageSize", v), notify=changed)
    fontWeight = Property(int, lambda s: s._v["fontWeight"], lambda s, v: s._set("fontWeight", v), notify=changed)
    letterSpacing = Property(float, lambda s: s._v["letterSpacing"], lambda s, v: s._set("letterSpacing", v), notify=changed)

    accent = Property(str, lambda s: s._v["accent"], lambda s, v: s._set("accent", v), notify=changed)
    bgPrimary = Property(str, lambda s: s._v["bgPrimary"], lambda s, v: s._set("bgPrimary", v), notify=changed)
    bgSecondary = Property(str, lambda s: s._v["bgSecondary"], lambda s, v: s._set("bgSecondary", v), notify=changed)
    bgTertiary = Property(str, lambda s: s._v["bgTertiary"], lambda s, v: s._set("bgTertiary", v), notify=changed)
    textColor = Property(str, lambda s: s._v["textColor"], lambda s, v: s._set("textColor", v), notify=changed)
    mutedColor = Property(str, lambda s: s._v["mutedColor"], lambda s, v: s._set("mutedColor", v), notify=changed)
    surfaceOpacity = Property(int, lambda s: s._v["surfaceOpacity"], lambda s, v: s._set("surfaceOpacity", v), notify=changed)

    bgType = Property(str, lambda s: s._v["bgType"], lambda s, v: s._set("bgType", v), notify=changed)
    bgColor = Property(str, lambda s: s._v["bgColor"], lambda s, v: s._set("bgColor", v), notify=changed)
    gradColor1 = Property(str, lambda s: s._v["gradColor1"], lambda s, v: s._set("gradColor1", v), notify=changed)
    gradColor2 = Property(str, lambda s: s._v["gradColor2"], lambda s, v: s._set("gradColor2", v), notify=changed)
    gradAngle = Property(int, lambda s: s._v["gradAngle"], lambda s, v: s._set("gradAngle", v), notify=changed)
    bgImage = Property(str, lambda s: s._v["bgImage"], lambda s, v: s._set("bgImage", v), notify=changed)
    imageBlur = Property(int, lambda s: s._v["imageBlur"], lambda s, v: s._set("imageBlur", v), notify=changed)
    imageBrightness = Property(int, lambda s: s._v["imageBrightness"], lambda s, v: s._set("imageBrightness", v), notify=changed)
    imageFit = Property(str, lambda s: s._v["imageFit"], lambda s, v: s._set("imageFit", v), notify=changed)
    embedImage = Property(bool, lambda s: s._v["embedImage"], lambda s, v: s._set("embedImage", v), notify=changed)

    radius = Property(int, lambda s: s._v["radius"], lambda s, v: s._set("radius", v), notify=changed)
    buttonStyle = Property(str, lambda s: s._v["buttonStyle"], lambda s, v: s._set("buttonStyle", v), notify=changed)
    avatarShape = Property(str, lambda s: s._v["avatarShape"], lambda s, v: s._set("avatarShape", v), notify=changed)
    messageStyle = Property(str, lambda s: s._v["messageStyle"], lambda s, v: s._set("messageStyle", v), notify=changed)
    scrollbarStyle = Property(str, lambda s: s._v["scrollbarStyle"], lambda s, v: s._set("scrollbarStyle", v), notify=changed)

    glassBlur = Property(int, lambda s: s._v["glassBlur"], lambda s, v: s._set("glassBlur", v), notify=changed)
    hoverAnimations = Property(bool, lambda s: s._v["hoverAnimations"], lambda s, v: s._set("hoverAnimations", v), notify=changed)
    animationSpeed = Property(str, lambda s: s._v["animationSpeed"], lambda s, v: s._set("animationSpeed", v), notify=changed)
    accentGlow = Property(bool, lambda s: s._v["accentGlow"], lambda s, v: s._set("accentGlow", v), notify=changed)
    customCss = Property(str, lambda s: s._v["customCss"], lambda s, v: s._set("customCss", v), notify=changed)

    # -------------------------------------------------------------- computed
    @Property(str, notify=cssChanged)
    def cssText(self) -> str:
        if self._css_cache is not None:
            return self._css_cache
        try:
            self._css_cache = build_css(self._v)
        except Exception as exc:  # keep the UI alive on unexpected input
            self._css_cache = f"/* PDSTheme could not build the CSS: {exc} */"
        return self._css_cache

    @Property("QVariantMap", notify=changed)
    def ui(self) -> dict:
        """Derived surface colours as ``#AARRGGBB`` strings.

        Built by the exact same :func:`cssgen.derive` that powers the exported
        CSS, so the live preview and Discord stay pixel-consistent.
        """
        try:
            derived = derive(self._v)
        except Exception:
            derived = {}
        return {name: qt_color(item) for name, item in derived.items()}

    @Property(str, notify=changed)
    def previewImage(self) -> str:
        path = self._v["bgImage"]
        if path and os.path.isfile(path):
            return QUrl.fromLocalFile(path).toString()
        return ""

    @Property("QVariantList", constant=True)
    def presets(self):
        return [dict(p) for p in PRESETS]

    @Property("QVariantList", constant=True)
    def fontFamilies(self):
        return list(FONT_FAMILIES)

    @Slot(result=str)
    def suggestedCssName(self) -> str:
        return f"{slugify(self._v['themeName'])}.css"

    @Slot(result=str)
    def suggestedProjectName(self) -> str:
        return f"{slugify(self._v['themeName'])}.pds.json"

    # --------------------------------------------------------------- actions
    @Slot(str)
    def applyPreset(self, key: str) -> None:
        data = get_preset(key)
        if data:
            data.pop("key", None)
            self._apply(data)

    @Slot()
    def randomize(self) -> None:
        # Deliberately avoid the purple range (250–320) — PDSTheme's rule.
        hue = random.choice([8, 20, 32, 45, 145, 158, 172, 188, 200, 212, 340, 352])
        h = (hue + random.uniform(-6, 6)) % 360
        accent = hsl_hex(h, random.uniform(0.62, 0.82), random.uniform(0.52, 0.62))
        primary = hsl_hex(h, random.uniform(0.18, 0.30), 0.10)
        secondary = hsl_hex(h, random.uniform(0.16, 0.26), 0.072)
        tertiary = hsl_hex(h, random.uniform(0.14, 0.24), 0.05)
        text = hsl_hex(h, 0.18, 0.94)
        muted = hsl_hex(h, 0.12, 0.66)
        grad1 = hsl_hex(h, random.uniform(0.35, 0.5), 0.16)
        grad2 = hsl_hex((h + 25) % 360, 0.4, 0.05)
        self._apply(
            {
                "accent": accent,
                "bgPrimary": primary,
                "bgSecondary": secondary,
                "bgTertiary": tertiary,
                "textColor": text,
                "mutedColor": muted,
                "bgColor": grad2,
                "gradColor1": grad1,
                "gradColor2": grad2,
                "gradAngle": random.choice([120, 135, 150, 165, 200]),
                "radius": random.choice([8, 10, 12, 14, 16, 18, 20]),
                "buttonStyle": random.choice(BUTTON_STYLES),
                "avatarShape": random.choice(["circle", "squircle"]),
                "messageStyle": random.choice(["flat", "bubble"]),
                "bgType": "gradient",
            }
        )

    @Slot()
    def reset(self) -> None:
        self._apply(DEFAULTS)

    @Slot(str)
    def setImageFromUrl(self, url: str) -> None:
        path = QUrl(url).toLocalFile()
        if path:
            self._set("bgImage", path)
            self._set("bgType", "image")

    @Slot()
    def clearImage(self) -> None:
        self._set("bgImage", "")

    @Slot(str)
    def copyToClipboard(self, text: str) -> None:
        QGuiApplication.clipboard().setText(text)

    @Slot(str)
    def notify(self, message: str) -> None:
        self.toast.emit(message, "\uf00c")

    @Slot(str, str)
    def notifyIcon(self, message: str, icon: str) -> None:
        self.toast.emit(message, icon)

    @Slot(str, result=bool)
    def exportCss(self, url: str) -> bool:
        path = QUrl(url).toLocalFile()
        if not path:
            return False
        if not path.lower().endswith(".css"):
            path += ".css"
        try:
            Path(path).write_text(self.cssText, encoding="utf-8")
            return True
        except OSError:
            return False

    @Slot(str, result=bool)
    def saveProject(self, url: str) -> bool:
        path = QUrl(url).toLocalFile()
        if not path:
            return False
        if not path.lower().endswith(".json"):
            path += ".pds.json"
        payload = {
            "app": "PDSTheme",
            "format": 1,
            "settings": {k: self._v[k] for k in SCHEMA},
        }
        try:
            Path(path).write_text(
                json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8"
            )
            return True
        except OSError:
            return False

    @Slot(str, result=bool)
    def loadProject(self, url: str) -> bool:
        path = QUrl(url).toLocalFile()
        if not path:
            return False
        try:
            payload = json.loads(Path(path).read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return False
        values = payload.get("settings") if isinstance(payload, dict) else None
        if not isinstance(values, dict):
            return False
        for key, value in values.items():
            if key in SCHEMA:
                self._set(key, value, emit=False)
        self.changed.emit()
        return True

    # ------------------------------------------------------------ persistence
    def _load_settings(self) -> None:
        raw = self._settings.value("state", "")
        if not raw:
            return
        try:
            values = json.loads(raw)
        except ValueError:
            return
        if isinstance(values, dict):
            for key, value in values.items():
                if key in SCHEMA:
                    self._set(key, value, emit=False)

    def save_settings(self) -> None:
        try:
            self._settings.setValue(
                "state", json.dumps({k: self._v[k] for k in SCHEMA}, ensure_ascii=False)
            )
            self._settings.sync()
        except Exception:
            pass
