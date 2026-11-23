"""Small colour utilities shared by the CSS generator and the UI."""
from __future__ import annotations

import colorsys
import re

HEX_RE = re.compile(r"^#?([0-9a-fA-F]{6})$")
HEX_RE_LONG = re.compile(r"^#([0-9a-fA-F]{8})$")
HEX_RE_SHORT = re.compile(r"^#?([0-9a-fA-F]{3,4})$")


def norm_hex(value, fallback: str = "#000000") -> str:
    """Return a lowercase ``#rrggbb`` string or *fallback* when invalid.

    Accepts ``#rgb``, ``#argb``, ``#rrggbb`` and Qt's ``#aarrggbb`` form
    (the alpha prefix is dropped; the theme works with opaque colours).
    """
    if not isinstance(value, str):
        return fallback
    value = value.strip()
    m = HEX_RE.match(value)
    if m:
        return "#" + m.group(1).lower()
    m = HEX_RE_LONG.match(value)
    if m:
        return "#" + m.group(1)[2:].lower()
    m = HEX_RE_SHORT.match(value)
    if m:
        digits = m.group(1)
        if len(digits) == 4:
            digits = digits[1:]
        return "#" + "".join(ch * 2 for ch in digits).lower()
    return fallback


def hex_to_rgb(value: str) -> tuple[int, int, int]:
    value = norm_hex(value)
    return int(value[1:3], 16), int(value[3:5], 16), int(value[5:7], 16)


def rgb_to_hex(r: int, g: int, b: int) -> str:
    return "#{:02x}{:02x}{:02x}".format(
        max(0, min(255, round(r))),
        max(0, min(255, round(g))),
        max(0, min(255, round(b))),
    )


def mix(a: str, b: str, amount: float) -> str:
    """Blend *a* towards *b* by *amount* (0..1)."""
    amount = max(0.0, min(1.0, amount))
    ar, ag, ab = hex_to_rgb(a)
    br, bg, bb = hex_to_rgb(b)
    return rgb_to_hex(
        ar + (br - ar) * amount,
        ag + (bg - ag) * amount,
        ab + (bb - ab) * amount,
    )


def rgba(value: str, alpha: float) -> str:
    """CSS rgba() string from a hex colour and 0..1 alpha."""
    r, g, b = hex_to_rgb(value)
    return f"rgba({r}, {g}, {b}, {max(0.0, min(1.0, alpha)):.3f})"


def luminance(value: str) -> float:
    r, g, b = (c / 255 for c in hex_to_rgb(value))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def readable_on(value: str) -> str:
    """Dark or light text colour that reads well on *value*."""
    return "#081014" if luminance(value) > 0.55 else "#ffffff"


def hsl_hex(h: float, s: float, l: float) -> str:
    r, g, b = colorsys.hls_to_rgb((h % 360) / 360.0, max(0, min(1, l)), max(0, min(1, s)))
    return rgb_to_hex(r * 255, g * 255, b * 255)
