# rickroll-action

**Never gonna give you up. Never gonna let your CI be boring.**

A GitHub Action that rickrolls your pipeline - your logs, your job summary,
your artifacts, your pull requests, and (with a self-hosted runner) your
actual physical surroundings.

[![Rickroll Demo](https://github.com/shanerasm/rickroll-action/actions/workflows/demo.yml/badge.svg)](https://github.com/shanerasm/rickroll-action/actions/workflows/demo.yml)
![Astley daily commit](https://github.com/shanerasm/rickroll-action/actions/workflows/astley-commit.yml/badge.svg)
![Rickroll rate](https://img.shields.io/badge/rickroll_rate-100%25-red)
![License](https://img.shields.io/badge/license-MIT-yellow)

```text
$ git push
> Never gonna give you up, never gonna let you down
> Never gonna run around and desert your pipeline
> 1 build, 1 rickroll, 0 regrets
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

That's it. One step. Astley handles the rest.

## Chaos levels

| Level | What happens |
|---|---|
| `0` | Rainbow ANSI rickroll streaming through your job log |
| `1` | + Job summary hijacked + `never-gonna-let-you-down.zip` artifact (run `open_me.sh` inside) |
| `2` | + Astley comments on every pull request |
| `3` | + LAN blast: SSHes into a machine on your network and plays the real thing out loud |

## The always-passing check

This repo ships a workflow literally named **Never gonna give you up**
that always passes. Make it a required status check in branch protection.
Now every merge to `main` is blessed by Astley, unconditionally.

## The daily commit

A cron job commits one line of lyrics to `ROLLLOG.md` every day at 06:06 UTC,
authored by `Rick Astley <rick@astley.gov>`. The log grows forever.
Check the commit graph. It's beautiful. It's 66 minutes a day of Astley.
(06:06. It's 66. Get it?)

## Chaos level 3: make noise in your house

GitHub-hosted runners have no speakers. **Your** runners do. Register a
self-hosted runner on any machine with audio (a home server, a gaming PC,
a kitchen Mac Mini), then:

```yaml
- uses: shanerasm/rickroll-action@v1
  with:
    chaos_level: "3"
    audio: "1"
    lan_host: "neo"            # anything reachable: Tailscale name, LAN IP...
    lan_user: "shaner"
    lan_ssh_key: ${{ secrets.RICK_SSH_KEY }}
```

The runner SSHes to the target, drops `roll.sh` on it, and runs it with
`RICKROLL_AUDIO=1` - the machine plays the actual song through its actual
speakers while the CI badge stays cheerfully green. Tailscale not required
if your runner is already on the LAN; very recommended if it isn't.

Bonus targets: `afplay` on a Mac, `mpv` on Linux, a Plex force-cast to the
TV, a smart display, whatever. `roll.sh` is a single portable bash script -
it's in the artifact, grab it and go.

## Use it anywhere

It's a plain composite action. Point it at any repo, any org:

```yaml
- uses: shanerasm/rickroll-action@v1
```

Org-wide rickroll day: call it from a reusable workflow across every repo
in the org. Management will ask why the release notes all say
"never gonna let you down." Management will not be told.

## Built by an agent fleet

This action was designed, written, tested, and shipped end-to-end by an
autonomous multi-machine agent fleet (a macOS orchestrator, a Windows node,
a Linux server, and an Unraid box) with a human doing the approving.
The human did the approving.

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

MIT - Copyright (c) 2026 Rick Astley. He'd want it that way.
