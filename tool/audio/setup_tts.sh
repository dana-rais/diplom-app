#!/bin/sh
# Create .venv-tts at the repository root and install the pinned edge-tts
# (tool/audio/requirements-tts.txt, hash-checked, wheels only).
# Run from the repository root: sh tool/audio/setup_tts.sh
set -eu
py=python3
[ -x /opt/homebrew/bin/python3.12 ] && py=/opt/homebrew/bin/python3.12
command -v "$py" >/dev/null 2>&1 || { echo 'python3 not found' >&2; exit 1; }
"$py" -m venv .venv-tts
.venv-tts/bin/python -m pip install --quiet --require-hashes --only-binary=:all: \
  -r tool/audio/requirements-tts.txt
echo "edge-tts installed: .venv-tts/bin/edge-tts"
