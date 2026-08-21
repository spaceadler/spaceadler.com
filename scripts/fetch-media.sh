#!/bin/sh
# fetch-media.sh — restore the large media asset that is not kept in git.
#
# static/media/apollo-comms.mp3 is 68 MB of Apollo 11 air-to-ground audio. It
# is gitignored: committing it would put 68 MB into the repository's history
# permanently, where it cannot be removed without a rewrite. A fresh clone
# therefore has every layout, every word and every other asset, but not this
# file, and needs it put back before the COMM toggle does anything.
#
# There is no download URL baked in on purpose. The recording is NASA material
# and mirrors move; point the script at wherever you keep your copy:
#
#     SPACEADLER_MEDIA_URL="https://example.org/apollo-comms.mp3" ./scripts/fetch-media.sh
#
# or just copy the file into static/media/ by hand. The script's real job is to
# tell you loudly when it is missing, because the failure is otherwise silent:
# the site builds fine and the COMM button simply never plays.

set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="$ROOT/static/media/apollo-comms.mp3"

# Must match [params.comm].length in hugo.toml, or the "live since 1969" seek
# lands in the wrong place.
EXPECTED_LENGTH="4448.836"

if [ -f "$TARGET" ]; then
    printf 'present: %s (%s)\n' "$TARGET" "$(du -h "$TARGET" | cut -f1)"

    if command -v ffprobe >/dev/null 2>&1; then
        actual="$(ffprobe -v error -show_entries format=duration \
                          -of default=noprint_wrappers=1:nokey=1 "$TARGET")"
        printf 'duration: %s s (hugo.toml expects %s)\n' "$actual" "$EXPECTED_LENGTH"
        # Compare to the nearest second; the config value is exact to the ms.
        if [ "${actual%%.*}" != "${EXPECTED_LENGTH%%.*}" ]; then
            printf '\nWARNING: duration does not match [params.comm].length.\n'
            printf 'The COMM loop seeks to ((now - epoch) mod length). A wrong\n'
            printf 'length drifts a little further out of sync every cycle.\n'
            printf 'Set length = %s in hugo.toml, or use the matching file.\n' "$actual"
            exit 1
        fi
    else
        printf 'ffprobe not installed; skipping the duration check.\n'
    fi

    exit 0
fi

printf 'MISSING: %s\n\n' "$TARGET"

if [ -n "${SPACEADLER_MEDIA_URL:-}" ]; then
    printf 'downloading from %s\n' "$SPACEADLER_MEDIA_URL"
    mkdir -p "$(dirname "$TARGET")"
    # Download beside the target and move into place, so an interrupted
    # transfer never leaves a truncated file that looks valid.
    tmp="$TARGET.part"
    if command -v curl >/dev/null 2>&1; then
        curl -fL --progress-bar -o "$tmp" "$SPACEADLER_MEDIA_URL"
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$tmp" "$SPACEADLER_MEDIA_URL"
    else
        printf 'neither curl nor wget is available.\n' >&2
        exit 1
    fi
    mv "$tmp" "$TARGET"
    printf 'done. re-run this script to verify the duration.\n'
    exit 0
fi

cat <<'EOF'
No SPACEADLER_MEDIA_URL set, so there is nothing to fetch from.

Supply the file in one of two ways:

  1. Copy your own recording into static/media/apollo-comms.mp3
  2. Re-run with a URL:
       SPACEADLER_MEDIA_URL="https://.../apollo-comms.mp3" ./scripts/fetch-media.sh

The site builds and serves correctly without it. The only broken thing is the
COMM toggle, which will arm and then play silence.

If you substitute a different recording, run this script again: it checks the
duration against [params.comm].length in hugo.toml, which the loop arithmetic
depends on.
EOF
exit 1
