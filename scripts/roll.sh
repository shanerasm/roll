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
for arg in "$@"; do
  case "$arg" in
    --fast) FAST=1 ;;
    --lyrics-only) LYRICS_ONLY=1 ;;
  esac
done

if [ "${GITHUB_ACTIONS:-}" = "true" ] || [ "${CI:-}" = "true" ]; then FAST=1; fi

S() { [ "$FAST" = 1 ] || sleep "$1"; }

limited() {
  local secs="$1"; shift
  if command -v timeout >/dev/null 2>&1; then
    timeout "$secs" "$@" </dev/null
  else
    "$@" </dev/null &
    local p=$!
    sleep "$secs"
    kill "$p" 2>/dev/null
    wait "$p" 2>/dev/null
    return 0
  fi
}

# Restrained palette: white headline, amber accent, grey body. One green at
# the end because exit 0 is a success and deserves a color.
AMBER=214
GREY=245
WHITE=231
GREEN=40

headline() { printf '\033[1;38;5;%sm%s\033[0m\n' "$WHITE" "$1"; }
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
    for d in "${DANCE[@]}"; do printf '%s\n' "$d"; done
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
  export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"
  URL="${RICKROLL_URL:-https://www.youtube.com/watch?v=dQw4w9WgXcQ}"
  SECS="${RICKROLL_SECONDS:-45}"
  audio_tmp="$(mktemp "${TMPDIR:-/tmp}/rickroll-XXXXXX.m4a")"
  played=0
  if command -v yt-dlp >/dev/null 2>&1; then
    if yt-dlp --no-playlist --socket-timeout 10 --retries 2 -x --audio-format m4a \
         -o "$audio_tmp" "$URL" >/dev/null 2>&1 && [ -s "$audio_tmp" ]; then
      if command -v mpv >/dev/null 2>&1; then
        limited "$SECS" mpv --no-video --really-quiet "$audio_tmp" && played=1
      elif command -v afplay >/dev/null 2>&1; then
        limited "$SECS" afplay "$audio_tmp" && played=1
      fi
    fi
  elif command -v mpv >/dev/null 2>&1; then
    limited "$SECS" mpv --no-video --really-quiet "ytdl://dQw4w9WgXcQ" && played=1
  fi
  rm -f "$audio_tmp"
  [ "$played" = 1 ] || echo "roll.sh: no audio played (need yt-dlp plus mpv or afplay)" >&2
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
colored $GREEN "exit 0 - never gonna let you down"
