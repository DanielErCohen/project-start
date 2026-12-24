# Security

> ADAPT: at most 60 lines. This is a threat model, not a policy: it says what data exists, who must never see it, what we protect against, what is not a concern and what stops for {{OWNER}}. Draw the first section from `project/privacy.md` when the privacy module is installed. Delete this line when done.

## What data exists

- Each kind of data the product holds or touches, where it is stored and who it belongs to. Name the most sensitive kind first.

## Who must never see it

- The places and parties that must never receive real data: this repository, logs, test fixtures, crash reports, analytics events, URLs, prompts and model vendors. State what a session may read of a real account and what it must not copy.

## What we protect against

- One person reading another's data, and the rule that stops it (a test proves it).
- A secret or key that bypasses every access rule, in a repository, a build or a log.
- Data content in a log, a crash report, an analytics event or an error message.
- A work or test build reaching real data.
- A test door or debug mode shipping in a release build.

## What is not a concern

- Test data, test accounts and the local stack: use them freely.
- Values that are public by design, such as a public project token.
- A guard hook with known gaps is a guard, not a wall: it is no reason to avoid normal work.

## Hard stops that need {{OWNER}}'s word

- Any command against real data beyond reading the one row the work needs.
- A change to who can see data, to sharing, to telemetry or to which vendor receives data.
- A change to `.claude/settings.json` or `.claude/hooks/`.
- Sharing the product with anyone beyond its current users.

More: the path to `project/privacy.md`.
