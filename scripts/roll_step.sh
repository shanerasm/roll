#!/usr/bin/env bash
# Runner-side roll. Level 3 leaves the runner silent so the LAN target owns
# the song. A silent blast (rc=3) is a warning, never a red X.
set -u
AUDIO="${AUDIO_IN:-0}"
[ "${CHAOS:-0}" -ge 3 ] && AUDIO=0
rc=0
RICKROLL_AUDIO="$AUDIO" bash "${ACTION_PATH}/scripts/roll.sh" || rc=$?
if [ "$rc" -eq 3 ]; then
  echo "::warning::audio requested but no player on this runner (need yt-dlp plus ffmpeg plus mpv or afplay)"
  exit 0
fi
exit "$rc"
