#!/usr/bin/env bash
# Validate action inputs. Everything arrives via env, never interpolated:
# a crafted input value interpolated into bash executes before any case sees it.
set -u
case "${CHAOS:-}" in
  0|1|2|3) ;;
  *) echo "::error::chaos_level must be 0, 1, 2 or 3 (got: '$CHAOS')"; exit 1 ;;
esac
case "${AUDIO:-}" in
  ''|0|1) ;;
  *) echo "::error::audio must be 0, 1 or empty for auto (got: '$AUDIO')"; exit 1 ;;
esac
case "${SECS:-}" in
  ''|*[!0-9]*) echo "::error::audio_seconds must be 1-999"; exit 1 ;;
  *) [ "$SECS" -ge 1 ] && [ "$SECS" -le 999 ] || { echo "::error::audio_seconds must be 1-999"; exit 1; } ;;
esac
