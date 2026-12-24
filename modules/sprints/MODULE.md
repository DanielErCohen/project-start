# Module: sprints
Adds: `.claude/skills/sprint/SKILL.md`, `project/sprints/_template.md`, `project/sprints/_handoff.md`.
## Append
- CLAUDE.md | Sprints: run the sprint skill at session start and close; sprint files live in project/sprints/.
- project/plan.md | Current sprint: the newest file in project/sprints/ holds its status table and handoff.
- project/working-agreement.md | Session start also reads the newest sprint status table and handoff.
- project/working-agreement.md | Sprint rules: done means checked, so each lane runs the `verify` skill before it reports done; pace by weekly usage, so while the plan's percent used is above the percent of the week gone, no new lane starts and the ranked ones finish (the owner ranks); a sprint whose lanes need no device can run as one Project in the Claude app's Code tab, while builds and device work stay in local sessions.
## Manual
- Check that the sprint skill's build step matches the installed merge mode: in solo mode pieces are committed in order on the default branch, with no branches.
- Before the first sprint, confirm the Claude app's Projects are available on the plan and that the weekly usage reading is where the owner can see it.
