#!/usr/bin/env bash
# You have been rickrolled. There is no escape. There is only Astley.
URL="https://www.youtube.com/watch?v=dQw4w9WgXcQ"
if command -v open >/dev/null 2>&1; then
  open "$URL"
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$URL"
else
  echo "No browser found. Open this manually, coward:"
  echo "$URL"
fi
