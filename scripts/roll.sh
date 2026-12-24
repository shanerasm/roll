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
#   RICKROLL_AUDIO=1   also play the real thing (needs mpv or yt-dlp+afplay)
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

# In CI logs, \r animation and sleeps are pointless - go fast.
if [ "${GITHUB_ACTIONS:-}" = "true" ] || [ "${CI:-}" = "true" ]; then FAST=1; fi

S() { [ "$FAST" = 1 ] || sleep "$1"; }

# 256-color rainbow palette (red -> orange -> yellow -> green -> cyan -> blue -> violet)
PALETTE=(196 202 208 214 220 226 190 154 118 82 46 47 48 49 50 51 45 39 33 27)

rainbow_line() {
  local s="$1" i ch
  for ((i = 0; i < ${#s}; i++)); do
    ch="${s:i:1}"
    printf '\033[38;5;%sm%s\033[0m' "${PALETTE[i % ${#PALETTE[@]}]}" "$ch"
  done
  printf '\n'
}

colored() { printf '\033[38;5;%sm%s\033[0m\n' "$1" "$2"; }

# One-line dancing Astley (arms go up, arms go down, spin, point)
DANCE=(' o/  ' '\o/ ' ' o7 ' ' \o/ ' 'o\| ' ' /|o ')

dance() {
  local n="$1" i d
  if [ -t 1 ]; then
    for ((i = 0; i < n; i++)); do
      for d in "${DANCE[@]}"; do
        printf '\033[38;5;226m%s\033[0m\r' "$d"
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

# Optional real audio, in the background, for self-hosted runners with speakers.
if [ "${RICKROLL_AUDIO:-0}" = "1" ]; then
  URL="https://www.youtube.com/watch?v=dQw4w9WgXcQ"
  if command -v mpv >/dev/null 2>&1; then
    ( mpv --no-video --really-quiet "$URL" >/dev/null 2>&1 & )
  elif command -v yt-dlp >/dev/null 2>&1 && command -v afplay >/dev/null 2>&1; then
    ( yt-dlp -x --audio-format m4a -o /tmp/rickroll.m4a "$URL" >/dev/null 2>&1 && afplay /tmp/rickroll.m4a >/dev/null 2>&1 & )
  fi
fi

rainbow_line "N E V E R   G O N N A   G I V E   Y O U   U P"
colored 220 "          Rick Astley - Never Gonna Give You Up (Official Video)"
echo ""
dance 6

i=0
for line in "${VERSE[@]}"; do
  colored "${PALETTE[i % ${#PALETTE[@]}]}" "$line"
  i=$((i + 1))
  S 0.3
done

echo ""
dance 6
colored 214 "Gonna give you up, gonna let you down"
colored 208 "Gonna run around, gonna make you cry"
colored 202 "Gonna say goodbye, gonna tell a lie"
colored 196 "...and hurt you"
echo ""
dance 8

rainbow_line "T H I S   P I P E L I N E   H A S   B E E N   R I C K R O L L E D"
colored 46 "exit 0 - never gonna let you down"
