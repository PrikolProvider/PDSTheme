#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

PY=""
if [ -x "../.venv-pds/bin/python" ]; then
  PY="../.venv-pds/bin/python"
elif [ -x ".venv-pds/bin/python" ]; then
  PY=".venv-pds/bin/python"
else
  PY=".venv-pds/bin/python"
  echo "Creating virtualenv: .venv-pds"
  python3 -m venv .venv-pds
  .venv-pds/bin/pip install -q -r requirements.txt
fi

$PY -m PyInstaller --clean --distpath build/dist --workpath build/work PDSTheme.spec

echo "Linux executable built: build/dist/PDSTheme/PDSTheme"
