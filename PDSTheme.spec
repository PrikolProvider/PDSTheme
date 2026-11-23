from PyInstaller.utils.hooks import collect_submodules
from pathlib import Path
import sys

APP_ROOT = Path(__file__).parent.resolve()

a = Analysis(  # noqa: F821
    [str(APP_ROOT / 'run.py')],
    pathex=[str(APP_ROOT)],
    hiddenimports=(
        collect_submodules('PySide6.QtQuick')
        + collect_submodules('PySide6.QtCore')
        + collect_submodules('PySide6.QtGui')
        + collect_submodules('PySide6.QtQml')
    ),
    datas=[
        (str(APP_ROOT / 'qml'), 'qml'),
        (str(APP_ROOT / 'i18n'), 'i18n'),
        (str(APP_ROOT / 'assets'), 'assets'),
    ],
)

pyz = PYZ(a.pure, a.zipped_data)  # noqa: F821

exe_icon = ''
if sys.platform == 'win32':
    icon = APP_ROOT / 'assets' / 'icon.svg'
    if icon.exists():
        exe_icon = str(icon)

exe = EXE(  # noqa: F821
    pyz,
    a.scripts,
    a.binaries,
    a.zipfiles,
    a.datas,
    [],
    exe=Name('PDSTheme'),  # noqa: F821
    icon=exe_icon if exe_icon else None,
    console=False,
    debug=False,
    strip=False,
    upx=False,
    runtime_hooks=[],
    options=[],
)
