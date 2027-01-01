# Module: design
Adds: `.claude/rules/design-system.md`, `scripts/check-colors.sh`, `scripts/colors-allowed.txt`, `scripts/check-gallery.sh`, `project/looks.md`.
## Append
- CLAUDE.md | Look and components: .claude/rules/design-system.md loads on its paths; project/looks.md holds the study and the pick.
- docs/DESIGN.md | One token source feeds the app, the site and the emails. This page names the files that hold the values and repeats none of them.
- project/working-agreement.md | The look: the owner picks it from full screens. A visible change of look is shown before and after, and waits for the owner.
## Manual
- Set `SRC_DIRS` and `TOKEN_FILES` in `scripts/check-colors.sh`, and the component folder in `scripts/check-gallery.sh`. With the code module, `scripts/check.sh` runs both by itself.
- See each check fail once: type a color in a screen, add a component without a gallery page, run the check, undo.
- Set `paths` in `.claude/rules/design-system.md` to the folders holding screens, styles and email templates.
- A private product, or a stack with no gallery tool: delete `scripts/check-gallery.sh` and what the rule says about the gallery, with the reason in `project/looks.md`. A private product drops the lint rule too, and keeps one look study and the color check.
