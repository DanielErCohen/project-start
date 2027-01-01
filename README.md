# project-start

A starter that an agent installs into a new or existing project after it interviews and challenges you. It takes the project from the idea to publishing in nine stages, and supplies what Claude Code lacks: the project's facts, who decides what, what waits on you, checks, guards and rules, each traced to a failure in [LEARNINGS.md](LEARNINGS.md).

Distilled from building a live consumer app, a B2B tool I later stopped and a mobile app in progress, with Claude doing the build.

## Start

**In Claude Code.** Clone this repo outside your project, open Claude Code in your project folder and paste:

```text
Start a project from <path>/project-start/START.md
```

With GitHub's Download ZIP, unzip it and use that folder's path, which ends in `project-start-main`.

Needs git 2.28 or later, Claude Code 2.1.354 or later and, on Windows, Git Bash. The models in the working agreement need that version. The guard's `onFailure: "block"` setting needs 2.1.295 ([hooks reference](https://code.claude.com/docs/en/hooks)); on an older one a crash of the guard lets the call through. Check with `claude --version`. On an existing repo the installer never overwrites: it writes `<file>.project-start` beside yours to merge. START.md is for Claude Code only.

**In the Claude app, no terminal.** Paste this into a new chat. It interviews and challenges you, then returns `brief.md`, `owner.md` and, for personal data, a privacy block. Keep them in a Claude Project's files or a notes or docs app; the Claude Code path installs the rest later.

```text
Interview me for a new project, one question at a time, each with a default I accept by saying "ok": 1 name and one line; 2 who it is for, and when one of them last paid, switched or complained; 3 smallest useful version; 4 what result by what date would make me stop; 5 hours per week and monthly spend ceiling, as numbers; 6 code or no code, and the stack I know; 7 where people reach it; 8 personal data, including other people's data I paste into chats; 9 who else decides; 10 the three things that must never go wrong; 11 my devices and sessions; 12 where the repo lives; 13 private, public or paid; 14 what it replaces, and which products its users like; 15 who has said yes to trying the first build. Ask 13 to 15 right after 2.
Skip what my notes answer. Challenge only on a red flag: your assessment, the strongest counter, one recommendation. When the remaining defaults are good enough, stop and list them.
Never take a bare "ok" on question 8: ask what data, whose, and which tool may see it. If the project is for an employer or a client, ask me to check their rules on AI tools first.
Then return markdown blocks. brief.md: what it is, who it is for, what it does, what it does not do, each belief with an "it is wrong if" line, kill lines with a number, a read date in the calendar and a decision per outcome (one review date for a private or learning project). owner.md: each item waiting on me as a plain title expanded into every step with a default, each decision for me with the question, the strongest counter, one recommendation and a default, and where each account and secret lives. When personal data is in scope, a privacy block: the data, whose it is, which tools may see it, what is never pasted.
```

**By hand.** Answer the fifteen fields in [QUESTIONS.md](QUESTIONS.md), pick modules from its trigger table.

From the project-start folder:

```text
sh tools/install.sh --target ~/my-project --mode solo --code --modules privacy
```

`--mode` is `solo` (default), `orchestrator`, `human-review` or `issues-only`. Fill every `{{TOKEN}}` and `> ADAPT:` passage, then check the install:

```text
sh tools/verify.sh --target ~/my-project
```

## What you get

- `CLAUDE.md` under 60 lines, and a `project/` folder: brief, path, plan, decisions, owner list, working agreement (decision rights, merge mode, models) and glossary.
- [The path](core/files/project/path.md): market, job and problem, options, prototype, design, build setup, build and test, launch readiness, publish and after. Each stage has its questions, its output and its exit, and a private project skips what it does not need.
- Permissions in `.claude/settings.json` (denies for env files, private folders and the credential folders `~/.ssh`, `~/.aws`, `~/.config/gh`, `~/.gnupg`, `~/.kube`), and one tested guard hook against force pushes, destructive resets and env-file edits.
- With `--code`: a local check script, testing, comment and git rules for your mode, and an engineering-docs rule.
- [PRINCIPLES.md](PRINCIPLES.md) holds the reasoning and sources; [LEARNINGS.md](LEARNINGS.md) maps each failure to the file that holds its rule.

## Modules

Installed only when your answers call for them, per the trigger table in [QUESTIONS.md](QUESTIONS.md): `discovery` (market, testers, prototype), `design` (looks, one token source, two checks), `launch` (what stands before strangers come), `code`, `sprints` (batched work), `review`, `walks` (a real-target tester), `ui`, `ai-feature`, `builders` (parallel agents), `open-source`, `team`, `live-product`, `privacy`, `no-code`, `experiments`, `shutdown`.

## Limits

- The guard stops git from printing an env file, key or credential it is given by name. A glob, a path built by the shell, another reader such as `awk` or `cp`, or a history read such as `git log -p` still prints them. Keep secrets out of git, and turn on the [sandbox](https://code.claude.com/docs/en/sandboxing) where a hard wall matters.
- Hooks and permissions enforce only in Claude Code. The app path yields documents and no enforcement.
- Model names and Claude Code features are dated Jan '27, store rules too; the agent checks them first.
- The color check reads text. It misses a color by name, such as `red`, and one put together at run time.
- The installer copies files: no network, no remote, no account.

## License

MIT, see [LICENSE](LICENSE).
