#!/usr/bin/env bash
#
# roll.sh - rickroll your terminal or CI log. Self-contained, zero dependencies.
# Part of rickroll-action. Never gonna let you down.
#
# Usage:
#   roll.sh                 full show (auto-detects CI, drops sleeps + animation)
#   roll.sh --fast          no sleeps
#   roll.sh --lyrics-only   plain lyrics, no ANSI (great for artifacts)
#
# Env:
#   RICKROLL_AUDIO=1   play the real thing, foreground, time-limited
#                      (needs yt-dlp plus mpv or afplay)
#
set -u

FAST=0
LYRICS_ONLY=0
played=0
for arg in "$@"; do
  case "$arg" in
    --fast) FAST=1 ;;
    --lyrics-only) LYRICS_ONLY=1 ;;
  esac
done

if [ "${GITHUB_ACTIONS:-}" = "true" ] || [ "${CI:-}" = "true" ]; then FAST=1; fi

S() { [ "$FAST" = 1 ] || sleep "$1"; }

# Runs "$@" for at most $secs. Exit 124 (timeout hit the cap mid-song) counts
# as success - that is the song playing, not the player dying. Without timeout
# we check the player is actually still alive after the cap, so an instant
# crash is not reported as playback.
limited() {
  local secs="$1" rc p
  shift
  if command -v timeout >/dev/null 2>&1; then
    timeout "$secs" "$@" </dev/null
    rc=$?
    [ "$rc" -eq 0 ] || [ "$rc" -eq 124 ]
  else
    "$@" </dev/null &
    p=$!
    sleep "$secs"
    if kill -0 "$p" 2>/dev/null; then
      kill "$p" 2>/dev/null
      wait "$p" 2>/dev/null
      return 0
    fi
    wait "$p" 2>/dev/null
    return $?
  fi
}

# The Astley palette, sourced from the actual video instead of generic 1987:
#   39  club blue   - the lighting wash the whole video is drenched in
#   214 ginger amber- the one warm key light on Rick's hair
#   245 grey        - warehouse concrete, the deadpan verse
#   40  green       - exit 0, the only green in the pipe
#   trench black    - everything uncolored, the coat
CLUB=39
AMBER=214
GREY=245
GREEN=40

headline() { printf '\033[1;38;5;%sm%s\033[0m\n' "$CLUB" "$1"; }
colored() { printf '\033[38;5;%sm%s\033[0m\n' "$1" "$2"; }

DANCE=(' o/  ' '\o/ ' ' o7 ' ' \o/ ' 'o\| ' ' /|o ')

dance() {
  local n="$1" i d
  if [ -t 1 ]; then
    for ((i = 0; i < n; i++)); do
      for d in "${DANCE[@]}"; do
        printf '\033[38;5;%sm%s\033[0m\r' "$AMBER" "$d"
        S 0.12
      done
    done
    printf '\n'
  else
    # CI logs are not TTYs but they deserve the same amber
    for d in "${DANCE[@]}"; do printf '\033[38;5;%sm%s\033[0m\n' "$AMBER" "$d"; done
  fi
}

VERSE=(
  "Never gonna give you up"
  "Never gonna let you down"
  "Never gonna run around and desert you"
  "Never gonna make you cry"
  "Never gonna say goodbye"
  "Never gonna tell a lie and hurt you"
)

print_lyrics_plain() {
  echo "Rick Astley - Never Gonna Give You Up (Official Video)"
  echo "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
  echo ""
  local line
  for line in "${VERSE[@]}"; do echo "$line"; done
  echo ""
  echo "(chorus, x2, now playing in your head)"
}

if [ "$LYRICS_ONLY" = 1 ]; then
  print_lyrics_plain
  exit 0
fi

# Real audio: foreground + time-limited, survives job end, never eats stdin
# when streamed over ssh 'bash -s'.
if [ "${RICKROLL_AUDIO:-0}" = "1" ]; then
  # non-interactive ssh has a thin PATH (homebrew installs live elsewhere)
  export PATH="/opt/homebrew/bin:/usr/local/bin:${HOME:-/root}/.local/bin:$PATH"
  URL="${RICKROLL_URL:-https://www.youtube.com/watch?v=dQw4w9WgXcQ}"
  SECS="${RICKROLL_SECONDS:-45}"
  # mktemp -d, not mktemp file: yt-dlp refuses to clobber a pre-existing
  # output file, so a pre-created empty .m4a would skip the download
  audio_dir="$(mktemp -d "${TMPDIR:-/tmp}/rickroll-XXXXXX")"
  audio_tmp=""
  if command -v yt-dlp >/dev/null 2>&1; then
    if yt-dlp --no-playlist --socket-timeout 10 --retries 2 -x --audio-format m4a \
         -o "$audio_dir/rick.%(ext)s" "$URL" >/dev/null 2>&1; then
      audio_tmp="$(find "$audio_dir" -name 'rick.*' -size +0c 2>/dev/null | head -1)"
    fi
    if [ -n "$audio_tmp" ]; then
      if command -v mpv >/dev/null 2>&1; then
        limited "$SECS" mpv --no-video --really-quiet "$audio_tmp" && played=1
      elif command -v afplay >/dev/null 2>&1; then
        limited "$SECS" afplay "$audio_tmp" && played=1
      fi
    fi
  elif command -v mpv >/dev/null 2>&1; then
    limited "$SECS" mpv --no-video --really-quiet "ytdl://dQw4w9WgXcQ" && played=1
  fi
  rm -rf "$audio_dir"
  [ "$played" = 1 ] || echo "roll.sh: no audio played (need yt-dlp plus ffmpeg plus mpv or afplay)" >&2
fi

headline "N E V E R   G O N N A   G I V E   Y O U   U P"
colored $GREY "          Rick Astley - Never Gonna Give You Up (Official Video)"
echo ""
dance 6

for line in "${VERSE[@]}"; do
  colored $GREY "$line"
  S 0.3
done

echo ""
dance 6
colored $GREY "Never gonna give you up, never gonna let you down"
colored $GREY "Never gonna run around, never gonna make you cry"
colored $GREY "Never gonna say goodbye, never gonna tell a lie"
colored $AMBER "...and hurt you"
echo ""
dance 8

headline "T H I S   P I P E L I N E   H A S   B E E N   R I C K R O L L E D"
# audio was asked for and nothing played: distinct code so callers can warn
# instead of announcing a silent blast as a success - and no green lie above it
if [ "${RICKROLL_AUDIO:-0}" = 1 ] && [ "$played" = 0 ]; then
  colored $AMBER "exit 3 - silence (no player on this machine)"
  exit 3
fi
colored $GREEN "exit 0 - never gonna let you down"
exit 0
