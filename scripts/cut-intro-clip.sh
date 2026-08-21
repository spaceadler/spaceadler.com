#!/usr/bin/env bash
#
# cut-intro-clip.sh — carve the intro clip out of the Apollo 11 montage.
#
# The site intro plays a short clip of "That's one small step for a man,
# one giant leap for mankind." This script cuts that clip out of the full
# montage so the browser loads ~300 KB instead of ~7.7 MB on first paint.
#
# If the quote is not framed the way you want, re-run with a different START.
# Nothing else in the site needs to change — the layout always plays
# static/media/intro-clip.mp4.
#
# Usage:
#   ./scripts/cut-intro-clip.sh              # use the defaults below
#   ./scripts/cut-intro-clip.sh 61.5         # start at 61.5s, default duration
#   ./scripts/cut-intro-clip.sh 61.5 6.0     # start at 61.5s, run for 6.0s
#
set -euo pipefail

START="${1:-63.0}"
DURATION="${2:-5.0}"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${HERE}/static/media/apollo11.mp4"
OUT="${HERE}/static/media/intro-clip.mp4"

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "error: ffmpeg not found on PATH" >&2
    exit 1
fi

if [ ! -f "${SRC}" ]; then
    echo "error: source montage missing: ${SRC}" >&2
    exit 1
fi

# Fade the last 0.4s of picture and sound so the cut back to the site is not abrupt.
FADE_OUT_AT="$(awk -v d="${DURATION}" 'BEGIN { printf "%.3f", d - 0.4 }')"

# -ss before -i seeks fast; re-encoding (rather than -c copy) guarantees the clip
# opens on a real frame instead of the previous keyframe.
ffmpeg -y -v error \
    -ss "${START}" -t "${DURATION}" -i "${SRC}" \
    -vf "fade=t=in:st=0:d=0.3,fade=t=out:st=${FADE_OUT_AT}:d=0.4" \
    -af "afade=t=in:st=0:d=0.2,afade=t=out:st=${FADE_OUT_AT}:d=0.4" \
    -c:v libx264 -preset slow -crf 23 -pix_fmt yuv420p \
    -c:a aac -b:a 128k \
    -movflags +faststart \
    "${OUT}"

SIZE="$(du -h "${OUT}" | cut -f1)"
echo "wrote ${OUT}  (${SIZE}, start=${START}s, duration=${DURATION}s)"
