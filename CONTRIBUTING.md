# Contributing

By opening a pull request you acknowledge that you will:

- never gonna let us down (fix the CI)
- never gonna run around and desert the issue tracker
- never gonna tell a lie and hurt the maintainer (Rick)

## Rules

1. Fork it.
2. Rickroll it.
3. Push it.
4. Open a PR titled with a lyric.

The check named `Never gonna give you up` always passes, so the only thing
that can fail is your build, and that's on you.

## Running the tests

`Action tests` is the workflow that matters:

- `lint` — shellcheck + actionlint (pinned version)
- `matrix-roll` — chaos 0 and 1 on ubuntu and macos
- `invalid-input` — `chaos_level: banana` must fail loudly
- `level3-mock` — fake `ssh`/`yt-dlp`/`mpv` on PATH; asserts the audio flags
  cross the ssh boundary, that mpv actually runs, and that a silent blast is
  announced as silence (exit 3)
- `pr-comment` — exactly one idempotent comment per PR
- `lookup-failure` — dead token takes the warn-and-skip path, never spam

Run `roll.sh` locally before touching it: `bash scripts/roll.sh --fast`, and
for the audio paths, `RICKROLL_AUDIO=1 RICKROLL_SECONDS=5 bash scripts/roll.sh`.

## The palette rule

Club blue (39) headline, ginger amber (214) dancer, grey (245) verse, green
(40) on `exit 0`, trench black for everything else. No rainbow. The rainbow
was generic 1987; the video was club blue and one warm light on Rick's hair.
Keep it sourced from the artist, not the era.
