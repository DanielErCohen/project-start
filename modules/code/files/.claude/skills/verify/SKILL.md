---
name: verify
description: Checks a change by running the gate, running the app and walking the changed flow, then trying to break it. Use before any change to what the app does is called done, merged or pushed. Not for changes to `*.md` files or `.claude/` alone.
---
# Verify

Without this skill the owner is the only check of the running app, and finds in testing what a walk would have found first. The walk covers the changed flow only: no gallery, no full regression, and the owner sees a picture only for a failure or on request.

> ADAPT: name the real target (browser, simulator, device, running service, terminal) and the commands that start it, then delete this line.

1. **Gate.** Run `sh scripts/check.sh` from the branch's working copy and read its own exit code, because a command chained after it hides a failure. The full pre-merge steps live in `project/working-agreement.md`; this skill does not repeat them.
2. **Walk the changed flow.** Name the changed flow in one sentence. Start the app from the build under test and walk that flow on the real target with test data only. Where the walks module is installed, brief the `qa-tester` agent with the steps; otherwise walk it yourself and save the output. Where no device, browser or service is reachable from this session, write "not checked on a device" in the report and stop the walk there. A unit test is no substitute for the walk.
3. **Break it.** Try each on the changed flow:
   - odd input and a very long input;
   - leaving half-way and coming back;
   - the same action twice;
   - no network, or the service down;
   - a second day, so dates and totals roll over;
   - the largest text size, a second language and a slow connection, where the product has them.

> ADAPT: add one line per risk this product has and delete the ones it lacks, then delete this line.

4. **Report what ran and what it showed.** One line per step: ran or not ran, and the result. Name each failed check as "the app is wrong" or "the check is wrong", with the path of its saved output or picture. Never weaken a check to make it pass.
