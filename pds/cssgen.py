"""Turn the editor state into a ready-to-use Vencord / Vesktop theme.

The colour math in :func:`derive` is the single source of truth shared by the
live QML preview (via ``Backend.ui``) and the exported stylesheet, so what you
see in the preview is what Discord renders.

The generated CSS targets the 2026 Discord client. Instead of guessing at
hashed class names it drives Discord's own semantic CSS variables first and
only adds direct selectors for the large structural panels. That keeps the
theme working across Discord updates, and covers every screen — chat,
members, settings, profiles, menus and modals — not just the parts that happen
to appear in the preview.
"""
from __future__ import annotations

import base64
import mimetypes
import os
from pathlib import Path
from string import Template

from .utils import hex_to_rgb, mix, readable_on, rgba

APP_URL = "https://github.com/PrikolProvider/PDSTheme"

AVATAR_RADIUS = {"circle": "50%", "squircle": "32%", "square": "8%"}
IMAGE_FIT = {"cover": "cover", "contain": "contain", "stretch": "100% 100%"}
SPEED_MS = {"fast": 120, "normal": 200, "slow": 320}


def _comment(text: str) -> str:
    return " ".join(str(text).replace("*/", "* /").split())


def _font(name: str) -> str:
    return str(name).replace('"', "").replace("\\", "").strip() or "gg sans"


def _image_url(s: dict) -> tuple[str, str]:
    """Return (css_url, note). Empty url means fall back to a gradient."""
    path = str(s.get("bgImage") or "")
    if not path or not os.path.isfile(path):
        return "", "/* Background image was not found — a gradient is used instead. */"
    if not s.get("embedImage", True):
        # Reference the local file. Works on this machine only, keeps the CSS tiny.
        local = Path(path).resolve().as_posix()
        if not local.startswith("/"):
            local = "/" + local
        return f'url("file://{local}")', ""
    try:
        data = Path(path).read_bytes()
    except OSError:
        return "", "/* Background image could not be read — a gradient is used instead. */"
    mime = mimetypes.guess_type(path)[0] or "image/png"
    encoded = base64.b64encode(data).decode("ascii")
    return f'url("data:{mime};base64,{encoded}")', ""


def clamp_a(a: float) -> float:
    """Clamp surface alpha. 0.25 is also the QML preview floor."""
    return max(0.25, min(1.0, a))


def derive(s: dict) -> dict[str, tuple[str, float]]:
    """Canonical derived colours — shared by the exported CSS and the preview.

    Every entry maps a surface name to ``(hex, alpha)``. The QML preview
    consumes these through ``Backend.ui`` (as ``#AARRGGBB`` strings) and the
    CSS generator turns them into ``rgba()`` values, keeping both pixel-equal.
    """
    accent = s["accent"]
    bg_primary = s["bgPrimary"]
    bg_secondary = s["bgSecondary"]
    bg_tertiary = s["bgTertiary"]
    text = s["textColor"]

    a = clamp_a(s["surfaceOpacity"] / 100.0)
    bubble = mix(bg_secondary, text, 0.055)

    return {
        # main surfaces
        "window": (s["bgColor"], min(1.0, a + 0.02)),
        "titlebar": (bg_tertiary, min(1.0, a + 0.12)),
        "rail": (bg_tertiary, min(1.0, a + 0.06)),
        "sidebar": (bg_secondary, a),
        "chat": (bg_primary, a),
        "members": (bg_secondary, a),
        # headers & chrome
        "chatHeader": (bg_primary, min(1.0, a + 0.04)),
        "serverHeader": (bg_secondary, min(1.0, a + 0.04)),
        "userPanel": (bg_tertiary, min(1.0, a + 0.10)),
        "composer": (mix(bg_secondary, text, 0.05), min(1.0, a + 0.06)),
        # chat content
        "bubble": (bubble, min(1.0, a + 0.08)),
        "bubbleHover": (mix(bubble, accent, 0.07), min(1.0, a + 0.14)),
        "embed": (mix(bg_secondary, text, 0.05), min(1.0, a + 0.08)),
        "search": (text, 0.08),
        # accents
        "selected": (accent, 0.14),
        "mention": (accent, 0.18),
        "hover": (accent, 0.08),
        "rowHover": (text, 0.05),
        "floating": (mix(bg_secondary, text, 0.03), min(1.0, a + 0.08)),
    }


def css_color(item: tuple[str, float]) -> str:
    return rgba(item[0], item[1])


def qt_color(item: tuple[str, float]) -> str:
    """Qt ``#AARRGGBB`` string so QML can use the value directly."""
    r, g, b = hex_to_rgb(item[0])
    alpha = int(round(max(0.0, min(1.0, item[1])) * 255))
    return f"#{alpha:02X}{r:02X}{g:02X}{b:02X}"


def _variables(s: dict, ui: dict) -> dict[str, str]:
    accent = s["accent"]
    accent_on = readable_on(accent)
    text = s["textColor"]
    muted = s["mutedColor"]
    bg_primary = s["bgPrimary"]
    bg_secondary = s["bgSecondary"]
    bg_tertiary = s["bgTertiary"]
    a = clamp_a(s["surfaceOpacity"] / 100.0)

    faint = mix(muted, bg_tertiary, 0.38)
    line = rgba(text, 0.075)
    line_soft = rgba(text, 0.045)
    line_strong = rgba(text, 0.14)
    sidebar_high = rgba(mix(bg_secondary, text, 0.035), min(1.0, a + 0.10))

    v: dict[str, str] = {
        # PDSTheme derived surfaces (mirror the preview exactly)
        "--pds-window": css_color(ui["window"]),
        "--pds-titlebar": css_color(ui["titlebar"]),
        "--pds-rail": css_color(ui["rail"]),
        "--pds-sidebar": css_color(ui["sidebar"]),
        "--pds-chat": css_color(ui["chat"]),
        "--pds-members": css_color(ui["members"]),
        "--pds-chat-header": css_color(ui["chatHeader"]),
        "--pds-server-header": css_color(ui["serverHeader"]),
        "--pds-user-panel": css_color(ui["userPanel"]),
        "--pds-composer": css_color(ui["composer"]),
        "--pds-bubble": css_color(ui["bubble"]),
        "--pds-bubble-hover": css_color(ui["bubbleHover"]),
        "--pds-embed": css_color(ui["embed"]),
        "--pds-search": css_color(ui["search"]),
        "--pds-selected": css_color(ui["selected"]),
        "--pds-mention": css_color(ui["mention"]),
        "--pds-hover": css_color(ui["hover"]),
        "--pds-row-hover": css_color(ui["rowHover"]),
        "--pds-floating": css_color(ui["floating"]),
        "--pds-accent": accent,
        "--pds-accent-ink": accent_on,
        "--pds-radius": f"{int(s['radius'])}px",
        "--pds-anim": f"{SPEED_MS.get(s['animationSpeed'], 200)}ms",
        "--pds-glow": rgba(accent, 0.45),
        # Typography
        "--font-primary": '"{font}", "gg sans", "Noto Sans", "Helvetica Neue", Helvetica, Arial, sans-serif'.format(
            font=_font(s["fontFamily"])
        ),
        "--font-display": '"{font}", "gg sans", "Noto Sans", "Helvetica Neue", Helvetica, Arial, sans-serif'.format(
            font=_font(s["fontFamily"])
        ),
        "--font-headline": '"{font}", "gg sans", "Noto Sans", "Helvetica Neue", Helvetica, Arial, sans-serif'.format(
            font=_font(s["fontFamily"])
        ),
        "--font-code": '"{font}", "gg mono", "Source Code Pro", Consolas, "Courier New", monospace'.format(
            font=_font(s["codeFont"])
        ),
        # Modern Midnight-style token layer
        "--bg-1": mix(bg_tertiary, "#000000", 0.16),
        "--bg-2": bg_tertiary,
        "--bg-3": bg_secondary,
        "--bg-4": bg_primary,
        "--hover": rgba(text, 0.06),
        "--active": rgba(accent, 0.15),
        "--active-2": rgba(accent, 0.24),
        "--message-hover": rgba(text, 0.04),
        "--mention": f"linear-gradient(90deg, {rgba(accent, 0.16)}, transparent 72%)",
        "--mention-hover": f"linear-gradient(90deg, {rgba(accent, 0.22)}, transparent 72%)",
        "--reply": f"linear-gradient(90deg, {rgba(text, 0.075)}, transparent 72%)",
        "--reply-hover": f"linear-gradient(90deg, {rgba(text, 0.11)}, transparent 72%)",
        "--text-0": accent_on,
        "--text-1": text,
        "--text-2": text,
        "--text-3": text,
        "--text-4": muted,
        "--text-5": faint,
        "--accent-1": accent,
        "--accent-2": accent,
        "--accent-3": accent,
        "--accent-4": mix(accent, "#000000", 0.10),
        "--accent-5": mix(accent, "#000000", 0.20),
        "--accent-new": accent,
        "--border-light": line_soft,
        "--border": line,
        "--border-hover": rgba(accent, 0.34),
        "--button-border": line_strong,
        # Status colours
        "--online": "#3ddc97",
        "--dnd": "#ff6b81",
        "--idle": "#f5c66b",
        "--streaming": "#b18cff",
        "--offline": mix(muted, bg_tertiary, 0.30),
        # Classic surfaces
        "--background-primary": css_color(ui["chat"]),
        "--background-secondary": css_color(ui["sidebar"]),
        "--background-secondary-alt": css_color(ui["rail"]),
        "--background-tertiary": css_color(ui["rail"]),
        "--background-accent": rgba(accent, 0.16),
        "--background-floating": css_color(ui["floating"]),
        "--background-mobile-primary": css_color(ui["chat"]),
        "--background-mobile-secondary": css_color(ui["sidebar"]),
        "--background-nested-floating": css_color(ui["floating"]),
        "--background-message-hover": rgba(text, 0.04),
        "--background-modifier-hover": rgba(text, 0.06),
        "--background-modifier-active": rgba(accent, 0.14),
        "--background-modifier-selected": css_color(ui["selected"]),
        "--background-modifier-accent": line,
        "--background-modifier-border": line,
        "--background-modifier-cover": "rgba(0, 0, 0, 0.72)",
        "--channeltextarea-background": css_color(ui["composer"]),
        "--input-background": css_color(ui["composer"]),
        "--bg-overlay-app-frame": css_color(ui["window"]),
        "--bg-overlay-chat": css_color(ui["chat"]),
        "--bg-overlay-home": css_color(ui["chat"]),
        "--bg-overlay-home-card": css_color(ui["sidebar"]),
        "--bg-overlay-floating": css_color(ui["floating"]),
        "--home-background": css_color(ui["chat"]),
        "--home-card-background": css_color(ui["sidebar"]),
        # 2025 visual refresh surfaces
        "--background-base-lowest": css_color(ui["rail"]),
        "--background-base-lower": css_color(ui["sidebar"]),
        "--background-base-low": css_color(ui["chat"]),
        "--background-base-high": sidebar_high,
        "--background-base-higher": sidebar_high,
        "--background-base-highest": css_color(ui["floating"]),
        "--bg-base-primary": css_color(ui["chat"]),
        "--bg-base-secondary": css_color(ui["sidebar"]),
        "--bg-base-tertiary": css_color(ui["rail"]),
        "--background-surface-high": sidebar_high,
        "--background-surface-higher": sidebar_high,
        "--background-surface-highest": css_color(ui["floating"]),
        "--app-frame-background": css_color(ui["window"]),
        "--app-frame-border": line_soft,
        "--chat-background-default": css_color(ui["chat"]),
        "--card-background-default": sidebar_high,
        "--card-secondary-bg": css_color(ui["rail"]),
        "--background-code": rgba(mix(bg_secondary, "#000000", 0.16), min(1.0, a + 0.16)),
        "--background-code-addition": rgba("#3ddc97", 0.16),
        "--background-code-deletion": rgba("#ff6b81", 0.16),
        "--embed-background": css_color(ui["embed"]),
        "--input-background-default": css_color(ui["composer"]),
        "--input-text-default": text,
        "--input-placeholder-text-default": faint,
        "--modal-background": css_color(ui["floating"]),
        "--modal-footer-background": css_color(ui["sidebar"]),
        "--background-scrim": "rgba(0, 0, 0, 0.72)",
        "--background-scrim-lightbox": "rgba(0, 0, 0, 0.90)",
        "--background-mod-muted": rgba(text, 0.06),
        "--background-mod-normal": css_color(ui["sidebar"]),
        "--background-mod-strong": css_color(ui["rail"]),
        "--background-mod-subtle": rgba(text, 0.04),
        "--bg-surface-overlay-tmp": css_color(ui["floating"]),
        "--bg-surface-raised": css_color(ui["floating"]),
        "--user-profile-overlay-background": css_color(ui["floating"]),
        "--user-profile-overlay-background-hover": rgba(text, 0.06),
        "--user-profile-toolbar-background": css_color(ui["sidebar"]),
        "--user-profile-toolbar-border": line,
        "--user-profile-border": line,
        "--user-profile-background-hover": rgba(text, 0.06),
        "--user-profile-note-background-focus": css_color(ui["chat"]),
        "--profile-gradient-overlay": rgba(accent, 0.10),
        "--profile-gradient-section-box": rgba(text, 0.04),
        # Text and icons
        "--text-normal": text,
        "--text-muted": muted,
        "--text-default": text,
        "--text-strong": text,
        "--text-subtle": muted,
        "--text-link": accent,
        "--text-brand": accent,
        "--text-invert": accent_on,
        "--header-primary": text,
        "--header-secondary": muted,
        "--channels-default": muted,
        "--channel-icon": muted,
        "--chat-text-muted": faint,
        "--interactive-normal": muted,
        "--interactive-hover": text,
        "--interactive-active": text,
        "--interactive-muted": rgba(text, 0.35),
        "--interactive-background-active": rgba(accent, 0.16),
        "--interactive-background-hover": rgba(text, 0.06),
        "--interactive-background-selected": css_color(ui["selected"]),
        "--interactive-icon-default": muted,
        "--interactive-icon-hover": text,
        "--interactive-icon-active": text,
        "--interactive-text-default": muted,
        "--interactive-text-hover": text,
        "--interactive-text-active": text,
        "--icon-default": muted,
        "--icon-muted": faint,
        "--icon-strong": text,
        "--icon-subtle": muted,
        "--icon-link": accent,
        "--icon-invert": accent_on,
        "--icon-status-online": "var(--online)",
        "--icon-status-idle": "var(--idle)",
        "--icon-status-dnd": "var(--dnd)",
        "--icon-status-offline": "var(--offline)",
        "--white": text,
        "--white-500": text,
        # Mentions and messages
        "--mention-background": rgba(accent, 0.14),
        "--mention-foreground": accent,
        "--message-background-hover": rgba(text, 0.04),
        "--message-highlight-background-default": "var(--reply)",
        "--message-highlight-background-hover": "var(--reply-hover)",
        "--message-mentioned-background-default": "var(--mention)",
        "--message-mentioned-background-hover": "var(--mention-hover)",
        "--message-reacted-background-default": rgba(accent, 0.16),
        "--message-reacted-text-default": text,
        "--message-automod-background-default": rgba("#f5c66b", 0.14),
        "--message-automod-background-hover": rgba("#f5c66b", 0.20),
        # Reactions
        "--reaction-background-default": rgba(text, 0.055),
        "--reaction-background-hover": rgba(accent, 0.14),
        "--reaction-background-active": rgba(accent, 0.18),
        "--reaction-background-reacted-default": rgba(accent, 0.16),
        "--reaction-background-reacted-hover": rgba(accent, 0.24),
        "--reaction-border-default": "transparent",
        "--reaction-border-hover": rgba(accent, 0.30),
        "--reaction-border-active": rgba(accent, 0.40),
        "--reaction-border-reacted-default": rgba(accent, 0.40),
        "--reaction-text-default": text,
        "--reaction-text-hover": text,
        "--reaction-text-active": text,
        "--reaction-text-reacted-default": text,
        # Controls
        "--switch-background-default": rgba(text, 0.10),
        "--switch-background-hover": rgba(text, 0.15),
        "--switch-background-active": rgba(text, 0.15),
        "--switch-background-selected-default": accent,
        "--switch-background-selected-hover": mix(accent, "#000000", 0.10),
        "--switch-border-default": line,
        "--switch-border-hover": line_strong,
        "--switch-border-selected-default": "transparent",
        "--switch-border-selected-hover": "transparent",
        "--switch-thumb-background-default": text,
        "--switch-thumb-background-selected-default": accent_on,
        "--radio-background-default": rgba(text, 0.06),
        "--radio-background-hover": rgba(text, 0.10),
        "--radio-background-active": rgba(accent, 0.18),
        "--radio-background-selected-default": accent,
        "--radio-background-selected-hover": mix(accent, "#000000", 0.10),
        "--radio-border-default": line,
        "--radio-border-hover": rgba(text, 0.22),
        "--radio-border-active": accent,
        "--radio-border-selected-default": "transparent",
        "--radio-border-selected-hover": "transparent",
        "--checkbox-background-default": rgba(text, 0.06),
        "--checkbox-background-hover": rgba(text, 0.10),
        "--checkbox-background-active": rgba(accent, 0.18),
        "--checkbox-background-selected-default": accent,
        "--checkbox-background-selected-hover": mix(accent, "#000000", 0.10),
        "--checkbox-border-default": line,
        "--checkbox-border-hover": rgba(text, 0.22),
        "--checkbox-border-active": accent,
        "--checkbox-border-selected-default": "transparent",
        "--checkbox-border-selected-hover": "transparent",
        "--checkbox-icon-active": accent_on,
        "--slider-track-background": rgba(text, 0.12),
        # Borders / focus
        "--border-focus": accent,
        "--border-muted": line_soft,
        "--border-normal": line,
        "--border-strong": line_strong,
        "--border-subtle": line_soft,
        "--input-border-default": line,
        "--input-border-hover": rgba(text, 0.20),
        "--input-border-active": accent,
        "--input-border-error-default": "#ff6b81",
        "--textbox-markdown-syntax": muted,
        # Brand scale
        "--brand-experiment": accent,
        "--brand-experiment-360": accent,
        "--brand-experiment-500": accent,
        "--brand-experiment-560": mix(accent, "#000000", 0.12),
        "--brand-experiment-600": mix(accent, "#000000", 0.24),
        "--brand-260": mix(accent, "#ffffff", 0.55),
        "--brand-360": mix(accent, "#ffffff", 0.24),
        "--brand-500": accent,
        "--brand-560": mix(accent, "#000000", 0.12),
        "--brand-600": mix(accent, "#000000", 0.24),
        "--blurple-50": accent,
        "--control-brand-foreground": accent,
        "--control-brand-foreground-new": accent,
        "--background-brand": accent,
        "--logo-primary": accent,
        # Scrollbars
        "--scrollbar-thin-thumb": rgba(accent, 0.50),
        "--scrollbar-thin-track": "transparent",
        "--scrollbar-auto-thumb": rgba(accent, 0.50),
        "--scrollbar-auto-track": "transparent",
        "--scrollbar-auto-scrollbar-background": "transparent",
        "--scrollbar-auto-scrollbar-color-thumb": rgba(accent, 0.50),
        "--scrollbar-auto-scrollbar-color-track": "transparent",
        # Status semantics
        "--status-online": "var(--online)",
        "--status-positive": "var(--online)",
        "--status-positive-background": "var(--online)",
        "--status-danger": "var(--dnd)",
        "--status-warning": "var(--idle)",
        "--status-warning-background": "var(--idle)",
        "--status-speaking": "var(--online)",
        "--text-status-online": "var(--online)",
        "--text-status-idle": "var(--idle)",
        "--text-status-dnd": "var(--dnd)",
        "--text-status-offline": "var(--offline)",
        # Feedback and notices
        "--background-feedback-positive": rgba("#3ddc97", 0.16),
        "--background-feedback-info": rgba("#7cb8ff", 0.16),
        "--background-feedback-warning": rgba("#f5c66b", 0.16),
        "--background-feedback-critical": rgba("#ff6b81", 0.16),
        "--background-feedback-notification": accent,
        "--text-feedback-positive": "#3ddc97",
        "--text-feedback-info": "#7cb8ff",
        "--text-feedback-warning": "#f5c66b",
        "--text-feedback-critical": "#ff6b81",
        "--icon-feedback-positive": "#3ddc97",
        "--icon-feedback-info": "#7cb8ff",
        "--icon-feedback-warning": "#f5c66b",
        "--icon-feedback-critical": "#ff6b81",
        "--border-feedback-positive": rgba("#3ddc97", 0.32),
        "--border-feedback-info": rgba("#7cb8ff", 0.32),
        "--border-feedback-warning": rgba("#f5c66b", 0.32),
        "--border-feedback-critical": rgba("#ff6b81", 0.32),
        "--notice-background-info": rgba("#7cb8ff", 0.20),
        "--notice-background-positive": rgba("#3ddc97", 0.20),
        "--notice-background-warning": rgba("#f5c66b", 0.20),
        "--notice-background-critical": rgba("#ff6b81", 0.20),
        # Badges, progress, polls, spoilers
        "--badge-background-default": accent,
        "--badge-text-default": accent_on,
        "--badge-notification-background": accent,
        "--badge-expressive-background-default": accent,
        "--badge-expressive-text-default": accent_on,
        "--gradient-progress-pill-background": rgba(accent, 0.30),
        "--progressbar-indicator-background": accent,
        "--progressbar-track-background": rgba(text, 0.10),
        "--polls-victor-fill": rgba("#3ddc97", 0.20),
        "--polls-voted-fill": rgba(accent, 0.22),
        "--polls-normal-image-background": rgba(text, 0.08),
        "--spoiler-hidden-background": rgba(text, 0.10),
        "--spoiler-hidden-background-hover": rgba(text, 0.18),
        "--spoiler-revealed-background": rgba(text, 0.045),
        "--control-secondary-background-default": rgba(text, 0.06),
        "--control-secondary-background-hover": rgba(text, 0.10),
        "--control-secondary-background-active": rgba(text, 0.14),
        "--control-secondary-text-default": text,
        "--control-secondary-text-hover": text,
        "--control-secondary-text-active": text,
        "--control-secondary-icon-default": muted,
        "--control-secondary-icon-hover": text,
        "--control-secondary-icon-active": text,
        "--control-secondary-border-default": line,
        "--control-secondary-border-hover": rgba(text, 0.18),
        "--control-secondary-border-active": rgba(text, 0.24),
        "--control-icon-only-background-hover": rgba(text, 0.06),
        "--control-icon-only-background-active": rgba(text, 0.10),
        "--control-icon-only-icon-default": muted,
        "--control-icon-only-icon-hover": text,
        "--control-icon-only-icon-active": text,
    }

    # Filled buttons are Discord's default; the other styles override the same
    # semantic control tokens the client uses for every primary button.
    button_style = s.get("buttonStyle", "filled")
    if button_style == "soft":
        v.update({
            "--control-primary-background-default": rgba(accent, 0.18),
            "--control-primary-background-hover": rgba(accent, 0.26),
            "--control-primary-background-active": rgba(accent, 0.34),
            "--control-primary-text-default": accent,
            "--control-primary-text-hover": accent,
            "--control-primary-text-active": accent,
            "--control-primary-icon-default": accent,
            "--control-primary-icon-hover": accent,
            "--control-primary-icon-active": accent,
            "--redesign-button-primary-background": rgba(accent, 0.18),
            "--redesign-button-primary-pressed-background": rgba(accent, 0.30),
            "--redesign-button-primary-text": accent,
        })
    elif button_style == "outline":
        v.update({
            "--control-primary-background-default": "transparent",
            "--control-primary-background-hover": rgba(accent, 0.10),
            "--control-primary-background-active": rgba(accent, 0.18),
            "--control-primary-border-default": accent,
            "--control-primary-border-hover": accent,
            "--control-primary-border-active": accent,
            "--control-primary-text-default": accent,
            "--control-primary-text-hover": accent,
            "--control-primary-text-active": accent,
            "--control-primary-icon-default": accent,
            "--control-primary-icon-hover": accent,
            "--control-primary-icon-active": accent,
            "--redesign-button-primary-background": "transparent",
            "--redesign-button-primary-pressed-background": rgba(accent, 0.18),
            "--redesign-button-primary-text": accent,
            "--button-border": rgba(accent, 0.40),
        })
    elif button_style == "glass":
        glass_surface = rgba(mix(bg_secondary, text, 0.055), min(1.0, a + 0.10))
        v.update({
            "--control-primary-background-default": glass_surface,
            "--control-primary-background-hover": rgba(mix(bg_secondary, text, 0.085), min(1.0, a + 0.16)),
            "--control-primary-background-active": rgba(mix(bg_secondary, text, 0.11), min(1.0, a + 0.20)),
            "--control-primary-border-default": rgba(text, 0.14),
            "--control-primary-border-hover": rgba(accent, 0.45),
            "--control-primary-border-active": rgba(accent, 0.60),
            "--control-primary-text-default": text,
            "--control-primary-text-hover": text,
            "--control-primary-text-active": text,
            "--control-primary-icon-default": text,
            "--control-primary-icon-hover": text,
            "--control-primary-icon-active": text,
            "--redesign-button-primary-background": glass_surface,
            "--redesign-button-primary-pressed-background": rgba(mix(bg_secondary, text, 0.11), min(1.0, a + 0.20)),
            "--redesign-button-primary-text": text,
        })

    return v


# Structural selectors are intentionally based on the stable *meaningful*
# prefixes Discord uses (``sidebarList_``, ``members_``, ``chatContent_`` …),
# not the rotating hash suffix, so future client builds keep working.
_CSS = Template(r"""/**
 * @name $name
 * @description $description
 * @author $author
 * @version $version
 */

/* ============================================================================
 *  $name
 *  Generated with PDSTheme — a visual Discord theme studio.
 *  $app_url
 *
 *  Install:
 *    Vesktop  → Settings → Themes → Open Themes Folder → copy this file here.
 *    Vencord  → Settings → Themes → Local Themes → Open Folder.
 *  Then enable the theme in the list.
 * ========================================================================== */


/* ---------------------------------------------------------------------------
 *  1. Design tokens
 *
 *  Discord is built on CSS variables. Overriding the variables below themes
 *  every screen consistently — including screens the editor preview does not
 *  show (settings, profiles, menus, modals, voice and discovery).
 * ------------------------------------------------------------------------ */

:root,
body,
body.theme-dark,
body.theme-light,
.theme-dark,
.theme-light {
$var_lines
}


/* ---------------------------------------------------------------------------
 *  2. Typography
 * ------------------------------------------------------------------------ */

html,
body,
#app-mount,
[class^="appMount_"],
[class*=" appMount_"] {
    font-family: var(--font-primary) !important;
}

body {
    font-size: ${base_size}px;
}

[class^="messageContent_"],
[class*=" messageContent_"],
[class^="markup_"],
[class*=" markup_"],
[class^="slateTextArea_"],
[class*=" slateTextArea_"],
[class^="editor_"],
[class*=" editor_"],
textarea,
input {
    font-family: var(--font-primary) !important;
    letter-spacing: ${spacing}px;
}

[class^="messageContent_"],
[class*=" messageContent_"],
[class^="markup_"],
[class*=" markup_"] {
    font-size: ${message_size}px;
    font-weight: ${weight};
    line-height: 1.48;
}

pre,
code,
[class^="codeBlock_"],
[class*=" codeBlock_"],
[class^="codeLine_"],
[class*=" codeLine_"],
[class^="inlineCode_"],
[class*=" inlineCode_"] {
    font-family: var(--font-code) !important;
}


/* ---------------------------------------------------------------------------
 *  3. Background
 * ------------------------------------------------------------------------ */

$bg_block

/* Let the wallpaper / gradient behind the app show through the shell. */
html,
body,
#app-mount,
#app-mount > div,
[class^="app_"],
[class*=" app_"],
[class^="appAsidePanelWrapper_"],
[class*=" appAsidePanelWrapper_"],
[class^="appMount_"],
[class*=" appMount_"],
[class^="bg_"],
[class*=" bg_"] {
    background-color: transparent !important;
}

#app-mount {
    background: transparent !important;
}


/* ---------------------------------------------------------------------------
 *  4. Structural panels
 *
 *  Direct selectors guarantee panel separation even when Discord adds new
 *  nested wrappers around the same semantic regions.
 * ------------------------------------------------------------------------ */

/* Server rail */
[class^="guilds_"],
[class*=" guilds_"],
nav[class^="guilds"],
nav[class*=" guilds"] {
    background: $rail !important;
    background-color: $rail !important;
    border-right: 1px solid $line_soft !important;
}

/* Channel sidebar, DM list and settings sidebar */
[class^="sidebarList_"],
[class*=" sidebarList_"],
[class^="sidebar_"],
[class*=" sidebar_"],
[class^="privateChannels_"],
[class*=" privateChannels_"] {
    background: $sidebar !important;
    background-color: $sidebar !important;
}

[class^="sidebarList_"],
[class*=" sidebarList_"] {
    border-right: 1px solid $line_soft !important;
}

/* Chat */
[class^="chatContent_"],
[class*=" chatContent_"],
main[class^="chatContent_"] {
    background: $chat !important;
    background-color: $chat !important;
}

/* Chat titlebar */
[class^="subtitleContainer_"],
[class*=" subtitleContainer_"] {
    background: $chat_header !important;
    background-color: $chat_header !important;
    border-bottom: 1px solid $line_soft !important;
}

/* Server name header above the channel list */
[class^="sidebarList_"] [class^="header_"],
[class*=" sidebarList_"] [class^="header_"] {
    background: $server_header !important;
    background-color: $server_header !important;
}

/* Member list */
[class^="members_"],
[class*=" members_"],
[class^="membersWrap_"],
[class*=" membersWrap_"],
.chat_z_gUBg > .container_86es0b,
[class^="chatContent_"] ~ [class^="membersWrap_"] {
    background: $members !important;
    background-color: $members !important;
}

[class^="membersWrap_"],
[class*=" membersWrap_"],
[class^="members_"],
[class*=" members_"] {
    border-left: 1px solid $line_soft !important;
}

/* User panel (bottom of the channel sidebar) */
[class^="panels_"],
[class*=" panels_"] {
    background: $user_panel !important;
    background-color: $user_panel !important;
    border-top: 1px solid $line_soft !important;
    border-radius: calc(var(--pds-radius) * 0.75) !important;
}

/* Message composer */
[class^="channelTextArea_"],
[class*=" channelTextArea_"],
[class^="channelTextArea"],
[class*=" channelTextArea"] {
    background: $composer !important;
    background-color: $composer !important;
    border: 1px solid $line_soft !important;
    border-radius: calc(var(--pds-radius) * 0.80) !important;
}

[class^="form_"],
[class*=" form_"],
[class^="themedBackground_"],
[class*=" themedBackground_"] {
    background: transparent !important;
    background-color: transparent !important;
}

/* Search bars */
[class^="searchBar_"],
[class*=" searchBar_"],
[class^="searchBar"],
[class*=" searchBar"] {
    background: $search !important;
    background-color: $search !important;
    border-radius: calc(var(--pds-radius) * 0.65) !important;
}

/* Titlebar (Vesktop / Discord desktop) */
[class^="titleBar_"],
[class*=" titleBar_"],
[class^="typeWindows_"],
[class*=" typeWindows_"] {
    background: $titlebar !important;
    background-color: $titlebar !important;
    border-bottom: 1px solid $line_soft !important;
}

/* Settings */
[class^="standardSidebarView_"],
[class*=" standardSidebarView_"] {
    background: transparent !important;
}

[class^="sidebarRegion_"],
[class*=" sidebarRegion_"] {
    background: $sidebar !important;
}

[class^="contentRegion_"],
[class*=" contentRegion_"],
[class^="contentRegionScroller_"],
[class*=" contentRegionScroller_"] {
    background: $chat !important;
}

/* Keep inner scrollers and wrappers transparent so panel colours show. */
[class^="sidebarList_"] [class^="scroller_"],
[class*=" sidebarList_"] [class^="scroller_"],
[class^="privateChannels_"] [class^="scroller_"],
[class*=" privateChannels_"] [class^="scroller_"],
[class^="members_"] [class^="scroller_"],
[class*=" members_"] [class^="scroller_"],
[class^="chatContent_"] [class^="scroller_"],
[class*=" chatContent_"] [class^="scroller_"],
[class^="guilds_"] [class^="scroller_"],
[class*=" guilds_"] [class^="scroller_"],
[class^="typing_"],
[class*=" typing_"] {
    background: transparent !important;
    background-color: transparent !important;
}


/* ---------------------------------------------------------------------------
 *  5. Glass
 * ------------------------------------------------------------------------ */

$glass_block


/* ---------------------------------------------------------------------------
 *  6. Shapes
 * ------------------------------------------------------------------------ */

:root,
body,
.theme-dark,
.theme-light {
    --radius-xs: ${radius_xs}px;
    --radius-sm: ${radius_sm}px;
    --radius-md: ${radius_md}px;
    --radius-lg: ${radius_lg}px;
    --radius-xl: ${radius_xl}px;
    --radius-round: 9999px;
}

button,
[class^="button_"],
[class*=" button_"],
[class^="lookFilled_"],
[class*=" lookFilled_"],
[class^="lookOutlined_"],
[class*=" lookOutlined_"],
[class^="barButton_"],
[class*=" barButton_"],
[class^="actionButton_"],
[class*=" actionButton_"] {
    border-radius: var(--pds-radius) !important;
}

[class^="card_"],
[class*=" card_"],
[class^="modal_"],
[class*=" modal_"],
[class^="popout_"],
[class*=" popout_"],
[class^="menu_"],
[class*=" menu_"],
[class^="embedWrapper_"],
[class*=" embedWrapper_"],
[class^="userPopout_"],
[class*=" userPopout_"] {
    border-radius: calc(var(--pds-radius) + 4px) !important;
}

[class^="channelTextArea_"],
[class*=" channelTextArea_"],
[class^="textArea_"],
[class*=" textArea_"],
[class^="searchBar_"],
[class*=" searchBar_"],
[class^="input_"],
[class*=" input_"],
[class^="scrollableContainer_"],
[class*=" scrollableContainer_"] {
    border-radius: calc(var(--pds-radius) * 0.75) !important;
}

[class^="avatar_"],
[class*=" avatar_"],
img[class^="avatar_"],
img[class*=" avatar_"] {
    border-radius: $avatar_radius !important;
}


/* ---------------------------------------------------------------------------
 *  7. Buttons
 * ------------------------------------------------------------------------ */

$button_block


/* ---------------------------------------------------------------------------
 *  8. Messages
 * ------------------------------------------------------------------------ */

$message_block

/* Mentions, replies and links */
[class^="mention_"],
[class*=" mention_"] {
    background-color: var(--mention-background) !important;
    color: var(--mention-foreground) !important;
    border-radius: calc(var(--pds-radius) * 0.45);
}

[class^="mention_"]:hover,
[class*=" mention_"]:hover {
    background-color: $accent_30 !important;
}

[class^="mentioned_"],
[class*=" mentioned_"] {
    background: var(--mention) !important;
    background-color: transparent !important;
}

[class^="replying_"],
[class*=" replying_"] {
    background: var(--reply) !important;
    background-color: transparent !important;
}

[class^="mentioned_"]::before,
[class*=" mentioned_"]::before,
[class^="replying_"]::before,
[class*=" replying_"]::before {
    content: "";
    position: absolute;
    left: 0;
    top: calc(var(--radius-sm) / 2);
    bottom: calc(var(--radius-sm) / 2);
    width: 3px;
    border-radius: 3px;
    background: $accent;
}

a,
[class^="link_"],
[class*=" link_"] {
    color: $accent !important;
}

/* Reactions */
[class^="reaction_"],
[class*=" reaction_"] {
    background-color: var(--reaction-background-default) !important;
    border: 1px solid var(--reaction-border-default) !important;
    border-radius: calc(var(--pds-radius) * 0.60) !important;
}

[class^="reaction_"]:hover,
[class*=" reaction_"]:hover {
    background-color: var(--reaction-background-hover) !important;
    border-color: var(--reaction-border-hover) !important;
}

[class^="reaction_"][class*="reactionMe_"],
[class*=" reaction_"][class*="reactionMe_"] {
    background-color: var(--reaction-background-reacted-default) !important;
    border-color: var(--reaction-border-reacted-default) !important;
}

/* Embeds */
[class^="embedFull_"],
[class*=" embedFull_"],
[class^="embedWrapper_"],
[class*=" embedWrapper_"] {
    background: var(--embed-background) !important;
    border-left: 4px solid $accent !important;
    border-radius: calc(var(--pds-radius) * 0.75) !important;
}

/* Selected / hovered rows in channel and member lists */
[class^="modeSelected_"],
[class*=" modeSelected_"] {
    background-color: var(--pds-selected) !important;
    border-radius: calc(var(--pds-radius) * 0.55) !important;
}

[class^="modeSelected_"] [class^="name_"],
[class*=" modeSelected_"] [class^="name_"],
[class^="modeSelected_"] [class^="channelName_"],
[class*=" modeSelected_"] [class^="channelName_"] {
    color: $accent !important;
}

/* Typing dots and tiny chrome details */
[class^="typingDots_"] span,
[class*=" typingDots_"] span {
    background-color: $muted !important;
}

[class^="newMessagesBar_"],
[class*=" newMessagesBar_"],
[class^="barBase_"],
[class*=" barBase_"] {
    background: $accent !important;
    color: $accent_on !important;
    border-radius: calc(var(--pds-radius) * 0.55) !important;
}

[class^="divider_"],
[class*=" divider_"] {
    border-color: $accent !important;
}

/* Avoid leftover chips behind usernames and headers in some builds. */
[class^="username_"],
[class*=" username_"],
[class^="headerText_"],
[class*=" headerText_"],
[class^="nameTag_"],
[class*=" nameTag_"] {
    background: transparent !important;
    background-color: transparent !important;
}


/* ---------------------------------------------------------------------------
 *  9. Scrollbars
 * ------------------------------------------------------------------------ */

$scroll_block


/* ---------------------------------------------------------------------------
 *  10. Motion
 * ------------------------------------------------------------------------ */

$motion_block


/* ---------------------------------------------------------------------------
 *  11. Menus, modals and popouts
 * ------------------------------------------------------------------------ */

[class^="menu_"],
[class*=" menu_"],
[class^="popout_"],
[class*=" popout_"],
[class^="tooltip_"],
[class*=" tooltip_"],
[class^="modal_"],
[class*=" modal_"] {
    background: var(--background-floating) !important;
    background-color: var(--background-floating) !important;
    border: 1px solid $line !important;
    box-shadow: 0 12px 40px rgba(0, 0, 0, 0.45) !important;
}

[class^="menuItem_"],
[class*=" menuItem_"] {
    color: $text !important;
    border-radius: calc(var(--pds-radius) * 0.45) !important;
}

[class^="menuItem_"]:hover,
[class*=" menuItem_"]:hover,
[class^="menuItem_"]:focus,
[class*=" menuItem_"]:focus {
    background-color: var(--background-modifier-hover) !important;
}

[class^="backdrop_"],
[class*=" backdrop_"] {
    background-color: var(--background-modifier-cover) !important;
}

/* Settings rows, selected tabs and profiles */
[class^="side_"] [class^="item_"],
[class*=" side_"] [class^="item_"] {
    border-radius: calc(var(--pds-radius) * 0.55);
    color: $muted;
    transition: background-color var(--pds-anim) ease, color var(--pds-anim) ease;
}

[class^="side_"] [class^="item_"]:hover,
[class*=" side_"] [class^="item_"]:hover {
    background: $hover;
    color: $text;
}

[class^="side_"] [class^="item_"][class*="selected_"],
[class*=" side_"] [class^="item_"][class*="selected_"] {
    background: var(--pds-selected);
    color: $accent;
}

.user-profile-sidebar {
    background: var(--background-floating) !important;
    border-radius: calc(var(--pds-radius) + 2px) !important;
}

/* Keep text readable on every surface. */
[class^="menu_"] [class^="label_"],
[class*=" menu_"] [class^="label_"],
[class^="menuItem_"],
[class*=" menuItem_"] {
    color: $text !important;
}
""")

def build_css(s: dict) -> str:
    """Build the complete theme stylesheet from a settings dictionary."""
    name = _comment(s.get("themeName") or "PDSTheme Theme")
    description = _comment(s.get("themeDescription") or "A Discord theme made with PDSTheme.")
    author = _comment(s.get("themeAuthor") or "Anonymous")
    version = _comment(s.get("themeVersion") or "1.0.0")

    accent = s["accent"]
    accent_on = readable_on(accent)
    text = s["textColor"]
    muted = s["mutedColor"]
    bg_primary = s["bgPrimary"]
    bg_secondary = s["bgSecondary"]
    bg_tertiary = s["bgTertiary"]
    ui = derive(s)

    a = clamp_a(s["surfaceOpacity"] / 100.0)
    alpha = a
    anim = SPEED_MS.get(s["animationSpeed"], 200)
    radius = int(s["radius"])
    message_size = int(s["messageSize"])
    base_size = int(s["baseSize"])
    weight = int(s["fontWeight"])
    spacing = float(s["letterSpacing"])
    glass = int(s["glassBlur"])
    avatar_radius = AVATAR_RADIUS.get(s["avatarShape"], "50%")
    button_style = s.get("buttonStyle", "filled")

    line = rgba(text, 0.075)
    line_soft = rgba(text, 0.045)
    accent_30 = rgba(accent, 0.30)

    # ------------------------------------------------------------- background
    bg_type = s["bgType"]
    image_url, image_note = _image_url(s) if bg_type == "image" else ("", "")
    if bg_type == "image" and not image_url:
        bg_type = "gradient"

    if bg_type == "image":
        fit = IMAGE_FIT.get(s["imageFit"], "cover")
        blur = int(s["imageBlur"])
        bright = int(s["imageBrightness"])
        inset = -max(0, blur) * 2
        bg_block = f"""/* Wallpaper — applied behind the whole app. */
html {{
    background-color: {s['bgColor']} !important;
}}

body {{
    background-color: {s['bgColor']} !important;
}}

body::before {{
    content: "";
    position: fixed;
    inset: {inset}px;
    z-index: -1;
    background: {image_url} center / {fit} no-repeat;
    filter: blur({blur}px) brightness({bright}%);
    transform: scale(1.02);
    pointer-events: none;
}}"""
        if image_note:
            bg_block = image_note + "\n\n" + bg_block
    elif bg_type == "gradient":
        angle = int(s["gradAngle"])
        bg_block = f"""html,
body {{
    background: linear-gradient({angle}deg, {s['gradColor1']}, {s['gradColor2']}) fixed !important;
    background-color: {s['bgColor']} !important;
}}"""
    else:
        bg_block = f"""html,
body {{
    background: {s['bgColor']} !important;
    background-color: {s['bgColor']} !important;
}}"""

    # ------------------------------------------------------------------ glass
    glass_block = ""
    if glass > 0:
        glass_block = f"""/* Frosted panels — blur the wallpaper behind translucent surfaces. */
[class^="sidebar_"],
[class*=" sidebar_"],
[class^="sidebarList_"],
[class*=" sidebarList_"],
[class^="members_"],
[class*=" members_"],
[class^="membersWrap_"],
[class*=" membersWrap_"],
[class^="channelTextArea_"],
[class*=" channelTextArea_"],
[class^="panels_"],
[class*=" panels_"],
[class^="subtitleContainer_"],
[class*=" subtitleContainer_"],
[class^="titleBar_"],
[class*=" titleBar_"],
[class^="standardSidebarView_"],
[class*=" standardSidebarView_"] {{
    backdrop-filter: blur({glass}px) saturate(1.08);
    -webkit-backdrop-filter: blur({glass}px) saturate(1.08);
}}"""

    # ---------------------------------------------------------------- buttons
    primary_btn = (
        '[class*="lookFilled"][class*="colorBrand"], '
        '[class*="lookFilled"][class*="colorGreen"], '
        '[class*="lookFilled"][class*="colorRed"]'
    )
    if button_style == "soft":
        button_block = f"""{primary_btn} {{
    background-color: {rgba(accent, 0.18)} !important;
    color: {accent} !important;
    border-color: transparent !important;
}}

{primary_btn}:hover {{
    background-color: {rgba(accent, 0.26)} !important;
}}

{primary_btn}:active {{
    background-color: {rgba(accent, 0.34)} !important;
}}"""
    elif button_style == "outline":
        button_block = f"""{primary_btn} {{
    background-color: transparent !important;
    box-shadow: inset 0 0 0 1px {accent} !important;
    color: {accent} !important;
}}

{primary_btn}:hover {{
    background-color: {rgba(accent, 0.10)} !important;
}}

{primary_btn}:active {{
    background-color: {rgba(accent, 0.18)} !important;
}}"""
    elif button_style == "glass":
        glass_surface = rgba(mix(bg_secondary, text, 0.055), min(1.0, a + 0.10))
        glass_hover = rgba(mix(bg_secondary, text, 0.085), min(1.0, a + 0.16))
        button_block = f"""{primary_btn} {{
    background-color: {glass_surface} !important;
    border: 1px solid {rgba(text, 0.14)} !important;
    color: {text} !important;
    backdrop-filter: blur(10px);
    -webkit-backdrop-filter: blur(10px);
}}

{primary_btn}:hover {{
    background-color: {glass_hover} !important;
    border-color: {rgba(accent, 0.45)} !important;
}}"""
    else:  # filled
        button_block = f"""{primary_btn} {{
    background-color: {accent} !important;
    color: {accent_on} !important;
    border-color: transparent !important;
}}

{primary_btn}:hover {{
    background-color: {mix(accent, '#000000', 0.12)} !important;
}}"""

    if s.get("accentGlow"):
        button_block += f"""

[class*="lookFilled"][class*="colorBrand"]:hover {{
    box-shadow: 0 0 22px {rgba(accent, 0.42)} !important;
}}"""

    # --------------------------------------------------------------- messages
    message_sel = '[class^="message_"], [class*=" message_"]'
    if s["messageStyle"] == "bubble":
        message_block = f"""/* Chat bubbles — mirrors the PDSTheme preview. */
{message_sel} {{
    background-color: var(--pds-bubble) !important;
    border-radius: var(--pds-radius) !important;
    margin: 2px 10px 2px 8px !important;
    padding: 5px 12px 5px 10px !important;
    box-shadow: none !important;
    position: relative;
}}

{message_sel}:hover {{
    background-color: var(--pds-bubble-hover) !important;
}}

li[id^="chat-messages-"],
[class^="messageListItem_"],
[class*=" messageListItem_"] {{
    margin: 1px 0 !important;
}}"""
    else:
        message_block = f"""/* Flat chat. */
{message_sel} {{
    background: transparent !important;
    border-radius: var(--pds-radius) !important;
}}

{message_sel}:hover {{
    background-color: var(--pds-row-hover) !important;
}}

li[id^="chat-messages-"],
[class^="messageListItem_"],
[class*=" messageListItem_"] {{
    padding: 1px 8px !important;
    margin: 0 !important;
}}"""

    # ------------------------------------------------------------- scrollbars
    if s["scrollbarStyle"] == "hidden":
        scroll_block = """::-webkit-scrollbar {
    width: 0 !important;
    height: 0 !important;
}"""
    elif s["scrollbarStyle"] == "minimal":
        scroll_block = f"""::-webkit-scrollbar {{
    width: 8px;
    height: 8px;
}}

::-webkit-scrollbar-track {{
    background: transparent;
}}

::-webkit-scrollbar-thumb {{
    background: {rgba(text, 0.18)};
    border-radius: 999px;
}}

::-webkit-scrollbar-thumb:hover {{
    background: {rgba(text, 0.32)};
}}"""
    else:
        scroll_block = f"""::-webkit-scrollbar {{
    width: 10px;
    height: 10px;
}}

::-webkit-scrollbar-track {{
    background: transparent;
}}

::-webkit-scrollbar-thumb {{
    background: {rgba(accent, 0.45)};
    border: 2px solid transparent;
    background-clip: padding-box;
    border-radius: 999px;
}}

::-webkit-scrollbar-thumb:hover {{
    background: {accent};
    border: 2px solid transparent;
    background-clip: padding-box;
}}"""

    # ----------------------------------------------------------------- motion
    if s.get("hoverAnimations"):
        motion_block = f"""button,
a,
[class^="button_"],
[class*=" button_"],
[class^="link_"],
[class*=" link_"],
[class^="menuItem_"],
[class*=" menuItem_"],
[class^="reaction_"],
[class*=" reaction_"],
[class^="message_"],
[class*=" message_"],
[class^="lookFilled_"],
[class*=" lookFilled_"],
[class^="lookOutlined_"],
[class*=" lookOutlined_"] {{
    transition:
        background-color var(--pds-anim) ease,
        color var(--pds-anim) ease,
        border-color var(--pds-anim) ease,
        box-shadow var(--pds-anim) ease,
        opacity var(--pds-anim) ease;
}}

/* A tiny lift on icon buttons keeps the UI tactile without moving layout. */
[class^="button_"]:hover,
[class*=" button_"]:hover {{
    filter: brightness(1.04);
}}

[class^="button_"]:active,
[class*=" button_"]:active {{
    filter: brightness(0.96);
}}"""
    else:
        motion_block = "/* Hover animations are disabled. */"

    custom = str(s.get("customCss") or "").strip()

    var_lines = "\n".join(f"    {key}: {value};" for key, value in _variables(s, ui).items())

    css = _CSS.substitute(
        name=name,
        description=description,
        author=author,
        version=version,
        app_url=APP_URL,
        var_lines=var_lines,
        base_size=base_size,
        message_size=message_size,
        weight=weight,
        spacing=spacing,
        bg_block=bg_block,
        rail=css_color(ui["rail"]),
        sidebar=css_color(ui["sidebar"]),
        chat=css_color(ui["chat"]),
        members=css_color(ui["members"]),
        chat_header=css_color(ui["chatHeader"]),
        server_header=css_color(ui["serverHeader"]),
        user_panel=css_color(ui["userPanel"]),
        composer=css_color(ui["composer"]),
        search=css_color(ui["search"]),
        titlebar=css_color(ui["titlebar"]),
        line=line,
        line_soft=line_soft,
        glass_block=glass_block,
        radius_xs=max(4, int(radius * 0.4)),
        radius_sm=max(4, int(radius * 0.6)),
        radius_md=radius,
        radius_lg=int(radius * 1.2),
        radius_xl=int(radius * 1.5),
        avatar_radius=avatar_radius,
        button_block=button_block,
        message_block=message_block,
        scroll_block=scroll_block,
        motion_block=motion_block,
        accent=accent,
        accent_on=accent_on,
        accent_30=accent_30,
        text=text,
        muted=muted,
        hover=css_color(ui["hover"]),
    )

    if custom:
        css += f"""

/* ---------------------------------------------------------------------------
 *  12. Custom CSS
 * ------------------------------------------------------------------------ */

{custom}
"""
    else:
        css += """

/* ---------------------------------------------------------------------------
 *  12. Custom CSS — add your own rules in PDSTheme → Effects.
 * ------------------------------------------------------------------------ */
"""

    return css
