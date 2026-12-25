#!/usr/bin/env bash
# Level 3: stream roll.sh into a LAN machine over ssh and play the real thing.
set -u
if [ -z "${LAN_HOST:-}" ] || [ -z "${LAN_USER:-}" ] || [ -z "${LAN_KEY:-}" ]; then
  echo "::warning::LAN blast skipped: set lan_host, lan_user and lan_ssh_key"
  exit 0
fi
umask 077
d="$(mktemp -d)"
trap 'rm -rf "$d"' EXIT
printf '%s\n' "$LAN_KEY" > "$d/key"
if [ -n "${LAN_KNOWN_HOSTS:-}" ]; then
  printf '%s\n' "$LAN_KNOWN_HOSTS" > "$d/known_hosts"
  verify=(-o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$d/known_hosts")
elif ssh-keyscan -p "${LAN_PORT:-22}" -T 5 "$LAN_HOST" > "$d/known_hosts" 2>/dev/null && [ -s "$d/known_hosts" ]; then
  # keyscan trusts whoever answered; this is convenience, not verification.
  # Pin properly with lan_known_hosts if the host matters.
  verify=(-o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$d/known_hosts")
  echo "::warning::host key taken from ssh-keyscan of $LAN_HOST - trusts whoever answered; pin lan_known_hosts if it matters"
else
  verify=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null)
  echo "::warning::no host key for $LAN_HOST and ssh-keyscan failed - running unverified"
fi
# 10# so a leading zero ("089") is decimal, not a crash in bash arithmetic
SSH_TIMEOUT=45
[ "${AUDIO:-0}" = "1" ] && SSH_TIMEOUT=$((10#${AUDIO_SECONDS:-20} + 90))
run_ssh() {
  if command -v timeout >/dev/null 2>&1; then
    timeout "$SSH_TIMEOUT" ssh -i "$d/key" -p "${LAN_PORT:-22}" -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=5 "${verify[@]}" "$@"
  else
    ssh -i "$d/key" -p "${LAN_PORT:-22}" -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=5 "${verify[@]}" "$@"
  fi
}
# the remote shell does NOT see runner env - pass the audio flags explicitly
REMOTE_CMD="RICKROLL_AUDIO=${AUDIO:-0} RICKROLL_SECONDS=${AUDIO_SECONDS:-20} bash -s"
rc=0
run_ssh "$LAN_USER@$LAN_HOST" "$REMOTE_CMD" < "${ACTION_PATH}/scripts/roll.sh" || rc=$?
if [ "$rc" -ne 0 ] && [ "$rc" -ne 3 ]; then
  # Windows OpenSSH defaults to cmd.exe, where the env-prefix syntax dies;
  # retry with cmd-style set. Silence (3) and success (0) never retry.
  REMOTE_CMD="set RICKROLL_AUDIO=${AUDIO:-0}& set RICKROLL_SECONDS=${AUDIO_SECONDS:-20}& bash -s"
  case "$rc" in 255|124) ;;  # connection/auth/timeout: replaying would double the song
    *) rc2=0
       run_ssh "$LAN_USER@$LAN_HOST" "$REMOTE_CMD" < "${ACTION_PATH}/scripts/roll.sh" || rc2=$?
       rc=$rc2 ;;
  esac
fi
status=failed
case "$rc" in
  0) status=played
     echo "Blasted Astley onto $LAN_HOST (audio=${AUDIO:-0}, ${AUDIO_SECONDS:-20}s cap)" ;;
  3) status=silent
     echo "::warning::Blasted Astley onto $LAN_HOST but silence: no player there (need yt-dlp plus ffmpeg plus mpv or afplay)" ;;
  *) echo "::warning::LAN blast failed (ssh rc=$rc). Rick gave you up." ;;
esac
if [ -z "${LAN_HOST:-}" ] || [ -z "${LAN_USER:-}" ] || [ -z "${LAN_KEY:-}" ]; then status=skipped; fi
echo "status=$status" >> "${GITHUB_OUTPUT:-/dev/null}"
