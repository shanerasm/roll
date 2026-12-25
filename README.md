# rickroll-action

**Rickroll your CI logs, job summaries, PRs, and optionally your living room.**

A GitHub Action that hijacks your pipeline at four escalating chaos levels —
from ANSI in the job log all the way to playing the actual song out loud on
a machine in your house.

[![Rickroll Demo](https://github.com/shanerasm/rickroll-action/actions/workflows/demo.yml/badge.svg)](https://github.com/shanerasm/rickroll-action/actions/workflows/demo.yml)
![Action tests](https://github.com/shanerasm/rickroll-action/actions/workflows/test.yml/badge.svg)
![Rickroll rate](https://img.shields.io/badge/rickroll_rate-100%25-red)
![License](https://img.shields.io/badge/license-MIT-yellow)

![rickroll-action preview](assets/social_preview.png)

```text
$ git push
> NEVER GONNA GIVE YOU UP  (club blue headline, ginger dancer, grey verse)
> Job summary: hijacked by Astley
> Artifact: never-gonna-let-you-down-build-48213-1-815.zip
> 1 build, 1 rickroll, 0 regrets — exit 0
```

## Quickstart

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      # ... your actual build ...
      - uses: shanerasm/rickroll-action@v1
        with:
          chaos_level: "1"
```

One step. `chaos_level` is validated (`0`–`3`, anything else fails loudly).

## Chaos levels

| Level | What happens |
|---|---|
| `0` | ANSI rickroll streaming through your job log |
| `1` | + Job summary hijacked + `never-gonna-let-you-down-*.zip` artifact (unique per job, run `open_me.sh` inside) |
| `2` | + Astley comments on the PR — idempotently, one comment per PR that updates in place |
| `3` | + LAN blast: streams `roll.sh` over ssh to a machine on your network and plays the real thing through its speakers |

Level 3 fails **soft**: unreachable host, missing inputs, dead players — you
get a `::warning::`, never a red X. The roll continues in the log regardless.

**Getting level 3 to reach you from the outside world:** the runner has to be
able to ssh to your target. Two supported shapes, both used by
[rickroll-demo](https://github.com/shanerasm/rickroll-demo):

1. **Self-hosted runner on your LAN or tailnet** (what the demo uses): the
   runner already lives where the speakers are; `lan_host` is then a tailnet
   IP like `100.102.14.87` or a plain LAN address.
2. **GitHub-hosted runner joining your tailnet ephemerally**
   (`tailscale/github-action` with a narrow `tag:rick-ci`), then ssh to the
   tailnet IP.

Tailscale *funnel* will not carry raw ssh: its ingress proxies HTTP, so an
sshd behind it sees TLS-wrapped HTTP and hangs up. Use a port or a tunnel
that speaks TCP.

### Level 3 inputs

```yaml
- uses: shanerasm/rickroll-action@v1
  with:
    chaos_level: "3"
    # audio: auto-on at chaos 3 (speakers are the point); set "0" to stay quiet
    audio_seconds: "20"              # playback cap on the target, 1-999
    lan_host: "neo"                  # Tailscale name, LAN IP, whatever ssh reaches
    lan_user: "shaner"
    lan_ssh_key: ${{ secrets.RICK_SSH_KEY }}
    lan_known_hosts: ""              # optional; falls back to ssh-keyscan
```

The audio flags cross the ssh boundary explicitly (`RICKROLL_AUDIO=... RICKROLL_SECONDS=... bash -s`)
— runner env does not teleport.

Audio is automatic: on at chaos 3 (the LAN target has speakers; that is the
whole point), off elsewhere. At level 3 the runner itself stays silent even
if you set `audio: "1"` — the living room takes the song. Want audio on the
runner instead? Lower chaos:

```yaml
- uses: shanerasm/rickroll-action@v1
  with:
    chaos_level: "1"
    audio: "1"        # plays on the runner; needs yt-dlp + ffmpeg + mpv there
```

Requirements on the target: `bash`, and for audio `yt-dlp` plus `ffmpeg`
(`yt-dlp -x` needs it) plus `mpv` (Linux) or `afplay` (macOS).
The key is written to a `mktemp` dir with `umask 077`
and deleted on exit — no persistent `~/.ssh` litter on self-hosted runners.

## How it works

A composite action: one `roll.sh` (zero dependencies, bash only) streams through
your job log, optionally drops an artifact, optionally comments on the PR, and
at level 3 is piped straight into `ssh 'bash -s'` on a machine you own. Audio
flags cross the ssh boundary explicitly on the remote command line, because
runner env does not teleport.

The palette is sourced from the video, not from generic 1987: club blue (39)
headline, ginger amber (214) dancer, grey (245) verse, one green (40) on
`exit 0`. Everything else stays trench black.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `no audio played` warning | target missing `yt-dlp` + `ffmpeg` + `mpv`/`afplay` |
| `could not comment (fork PRs…)` | fork PRs get a read-only token; level 2 needs `pull-requests: write` and a same-repo PR |
| `no host key for …` warning | level 3 fell back to `ssh-keyscan`; set `lan_known_hosts` to pin properly |
| audio cuts off | `audio_seconds` caps playback; the ssh session gets `audio_seconds + 90` |
| silent blast announced | exit code 3 from `roll.sh` means audio was requested and nothing played — a `::warning::`, never a red X |

## The always-passing check

This repo ships a workflow whose **job** is literally named
`Never gonna give you up` (GitHub names status checks after jobs, not
workflows — that's the name you'll see in branch protection). Make it a
required check. Every merge to `main` is now blessed by Astley, unconditionally.

## The daily commit

Every day at 06:06 UTC — it's 66, that's the whole joke — `Rick Astley
<astley@users.noreply.github.com>` commits one random lyric to `ROLLLOG.md` on the
**`rolllog` branch**, so branch protection on `main` can never silence him.
One commit a day, forever. Check the branch graph. It's beautiful.

## PR comments (chaos 2)

- One comment per PR, updated in place via a hidden `<!-- rickroll-action -->`
  marker — no push spam.
- Your workflow needs `permissions: pull-requests: write`.
- Fork PRs get a read-only `GITHUB_TOKEN` by default, so comments from forks
  will warn and move on. That's GitHub, not us.

## Outputs

| Output | Description |
|---|---|
| `artifact-name` | Name of the uploaded artifact (empty at chaos 0) |

## Tested, honestly

The `Action tests` workflow runs on every push: **shellcheck** on the scripts,
**actionlint** on the action and workflows, the roll itself on a
ubuntu × macos matrix at levels 0–1, and a test that `chaos_level: banana`
fails exactly as promised. The "tested" claim in the fleet credits below is
load-bearing now.

## Roadmap: "Now Playing: Your Broken Build"

The plan for the homelab crowd: when `main` goes red, an ephemeral
GitHub-hosted runner joins your tailnet, pokes a tiny `rickd` container on
your server holding your Plex token, and **interrupts whatever is playing on
the TV with Rick, then resumes the movie at the exact offset**. Quiet hours,
cooldown, kill switch, one allowlisted player. Not built yet — it's the next
release. If you want to build it with us, the issues are open.

## Built by an agent fleet

Design, code, review, and release were done by an autonomous multi-machine
agent fleet: a macOS orchestrator, a Windows node, a Linux server, and an
Unraid box. A human supplied the tokens and checked the workflow box.

The v1.0.1 review that shaped this release was performed by Claude Opus 5.6
via OpenRouter, which found the broken LAN blast, the artifact collisions,
the misnamed required check, and the inverted lyrics. The fleet fixed them
in one sitting. Never gonna let a code review down.

## Lyrics

```
Never gonna give you up
Never gonna let you down
Never gonna run around and desert you
Never gonna make you cry
Never gonna say goodbye
Never gonna tell a lie and hurt you
```

## License

Plain MIT — Copyright (c) 2026 Shane Rasmussen, human author of record: the
tokens, the keys, the machines, and the review were his; the agent fleet
executed. In honor of Rick Astley, who never gave anyone a reason to stop
shipping.

No riders here, on purpose: an Anthropic model wrote most of these bytes,
and locking Anthropic out of its own output is a self-own. The
No-AI-Vendor Rider ([LICENSE-RIDER](LICENSE-RIDER)) is reserved for work
Shane wrote by hand — docs voice, palette specs, arrangements, the rest of
the shelf — where a training exclusion actually has teeth. Agents resident
on Shane's metal are persons under it, because the tokens came from a human
and the box got checked.
