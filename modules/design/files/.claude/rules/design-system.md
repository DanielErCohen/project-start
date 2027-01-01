---
paths: ["src/**", "app/**", "components/**", "ui/**", "styles/**", "emails/**"]
---
# Design system

> ADAPT: set `paths` to the folders holding screens, styles and email templates, and name the token file and the component folder below. Then delete this line.

- **One source.** Colors, type sizes, spacing and corners are written once, in the token file. The app, the site and the emails read from it or are generated from it. A value copied by hand stays behind at the next change.
- **No typed values.** A screen never types a color; `scripts/check-colors.sh` fails on one. An exception goes in `scripts/colors-allowed.txt` with its reason.
- **One name per value, one value per name.** A second name for the same value, or one name with two values in two systems, is a fault to fix when seen.
- **One base for everything tappable.** It asks for a label and a role, keeps the platform's minimum size and shows the press. Screens use it in place of the raw element, and a lint rule refuses the raw one.
- **Shared parts first.** A window, a field, a sheet or a button that exists is used. A new one is added to the shared folder with a gallery page, and the copies it replaces go in the same change.
- **The gallery shows the real components,** every state, at the largest text size. A drawing beside the code drifts from it. `scripts/check-gallery.sh` fails on a component with no page.
- **The base does not know the product.** Tokens, components and the words they need import nothing from the screens, so a second product can take them along.
- **Documents name files.** `docs/DESIGN.md` says which file holds a value. A number, a color or a font repeated in prose is wrong after the next change, and the next session builds from it.
