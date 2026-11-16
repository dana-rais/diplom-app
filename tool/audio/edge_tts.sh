#!/bin/sh
# Synthesize $KADAM_TEXT to $KADAM_OUT (mp3) with the edge-tts CLI.
# Build-time helper for tool/audio/audio_tool.dart (--engine cmd); the app
# itself never touches the network. Run from the repository root.
#
# Env in : KADAM_TEXT, KADAM_OUT, KADAM_LANG (kk|ru)   (set by audio_tool)
# Optional: KADAM_TTS_VOICE_KK, KADAM_TTS_VOICE_RU, KADAM_TTS_RATE (default -10%),
#          KADAM_EDGE_TTS (path to the edge-tts binary; must be executable)
set -u
err() { printf 'edge_tts: %s\n' "$*" >&2; }

[ -n "${KADAM_TEXT:-}" ] || { err 'KADAM_TEXT is empty (run via audio_tool.dart)'; exit 2; }
[ -n "${KADAM_OUT:-}" ] || { err 'KADAM_OUT is not set (run via audio_tool.dart)'; exit 2; }
case "${KADAM_LANG:-}" in
  kk) voice="${KADAM_TTS_VOICE_KK:-kk-KZ-AigulNeural}" ;;
  ru) voice="${KADAM_TTS_VOICE_RU:-ru-RU-SvetlanaNeural}" ;;
  *) err "KADAM_LANG must be kk or ru (got '${KADAM_LANG:-}')"; exit 2 ;;
esac
rate="${KADAM_TTS_RATE:--10%}"

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 2
if [ -n "${KADAM_EDGE_TTS:-}" ]; then
  bin="$KADAM_EDGE_TTS"
  [ -x "$bin" ] || { err "KADAM_EDGE_TTS is not executable: $bin"; exit 2; }
elif [ -x "$here/../../.venv-tts/bin/edge-tts" ]; then
  bin="$here/../../.venv-tts/bin/edge-tts"
else
  bin=$(command -v edge-tts 2>/dev/null) || {
    err 'edge-tts not found. Run: sh tool/audio/setup_tts.sh'; exit 2; }
  err "using edge-tts from PATH: $bin"
fi

mkdir -p "$(dirname "$KADAM_OUT")" || exit 1
tmp=$(mktemp -d "${TMPDIR:-/tmp}/edge_tts.XXXXXX") || exit 1
part=''
trap 'rm -rf "$tmp"; [ -z "$part" ] || rm -f "$part"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
printf '%s' "$KADAM_TEXT" > "$tmp/in.txt"

attempt=1; max=5; delay=2
while :; do
  rm -f "$tmp/out.mp3"
  if "$bin" --voice "$voice" --rate="$rate" --file "$tmp/in.txt" \
       --write-media "$tmp/out.mp3" >"$tmp/log" 2>&1 && [ -s "$tmp/out.mp3" ]; then
    # Hidden temp name in the destination dir: a SIGKILL never leaves a
    # visible file behind (and the rename stays on one filesystem).
    part="$(dirname -- "$KADAM_OUT")/.$(basename -- "$KADAM_OUT").part.$$"
    mv -f "$tmp/out.mp3" "$part" && mv -f "$part" "$KADAM_OUT" || {
      err "cannot write $KADAM_OUT"; exit 1; }
    part=''

    sleep 0.3
    exit 0
  fi
  if [ "$attempt" -ge "$max" ]; then
    err "failed after $max attempts: $(tail -c 300 "$tmp/log" | tr '\n' ' ')"
    exit 1
  fi
  err "attempt $attempt/$max failed; retrying in ${delay}s"
  sleep "$delay"; delay=$((delay * 2)); attempt=$((attempt + 1))
done
