#!/bin/sh
# Generate assets/audio/sfx/success.mp3: a soft two-note chime (C5 then G5),
# about 0.8 s, gentle fade in/out, no harsh highs. Needs only ffmpeg.
# Run from the repository root: sh tool/audio/make_sfx.sh
set -eu
out="${1:-assets/audio/sfx/success.mp3}"
mkdir -p "$(dirname "$out")"
ffmpeg -hide_banner -loglevel error -y \
  -f lavfi -i "sine=frequency=523.25:duration=0.45:sample_rate=44100" \
  -f lavfi -i "sine=frequency=1046.5:duration=0.45:sample_rate=44100" \
  -f lavfi -i "sine=frequency=783.99:duration=0.55:sample_rate=44100" \
  -f lavfi -i "sine=frequency=1568:duration=0.55:sample_rate=44100" \
  -filter_complex "
    [0]volume=1.0[a];[1]volume=0.2[b];[a][b]amix=inputs=2:normalize=0,afade=t=in:d=0.02,afade=t=out:st=0.15:d=0.3[n1];
    [2]volume=1.0[c];[3]volume=0.15[d];[c][d]amix=inputs=2:normalize=0,afade=t=in:d=0.02,afade=t=out:st=0.2:d=0.35,adelay=220|220[n2];
    [n1][n2]amix=inputs=2:normalize=0,lowpass=f=3500,loudnorm=I=-16:TP=-2:LRA=7,atrim=0:0.8,afade=t=out:st=0.7:d=0.1[o]" \
  -map "[o]" -ac 1 -ar 44100 -b:a 96k "$out"
echo "wrote $out"
