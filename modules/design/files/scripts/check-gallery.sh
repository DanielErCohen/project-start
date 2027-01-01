#!/bin/sh
# Fails when a shared component has no page in the gallery: button.tsx needs button.stories.tsx beside it. A component that
# cannot be shown alone says so in its first five lines with a reason:   // gallery: skip <reason>
# Files for one platform (button.web.tsx, button.android.tsx) count with the component they belong to.
# A run that finds no component fails: a check that measured nothing has not passed.
# Run it from anywhere inside the repository: `sh scripts/check-gallery.sh`. POSIX sh, no network.
# > ADAPT: set the folder of the shared components, their file ending and the ending of a gallery page, then delete this line.
set -u
COMPONENT_DIRS="src/components"
EXT="tsx"
PAGE="stories"

die() {
  printf 'gallery: %s\n' "$1" >&2
  exit 1
}

cd "$(git rev-parse --show-toplevel 2>/dev/null || echo .)" || die "cannot enter the repository"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/gallery.XXXXXX") || die "cannot create a temp folder"
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT TERM

: >"$TMP/all"
for d in $COMPONENT_DIRS; do
  [ -d "$d" ] && find "$d" -type d -name node_modules -prune -o -type f -name "*.$EXT" -print >>"$TMP/all"
done
grep -vE "\.(test|spec|$PAGE)\.$EXT\$" "$TMP/all" | sort >"$TMP/files"
[ -s "$TMP/files" ] || die "no component in: $COMPONENT_DIRS (set COMPONENT_DIRS in scripts/check-gallery.sh)"

: >"$TMP/missing"
while IFS= read -r f; do
  head -n 5 "$f" | grep -Eq 'gallery: skip +[^ ]' && continue
  base=${f%."$EXT"}
  case $base in
    *.web | *.native | *.ios | *.android) base=${base%.*} ;;
  esac
  [ -f "$base.$PAGE.$EXT" ] || printf '%s\n' "$f" >>"$TMP/missing"
done <"$TMP/files"

if [ -s "$TMP/missing" ]; then
  printf 'Components with no gallery page (add NAME.%s.%s beside the file, or "// gallery: skip REASON" in its first five lines):\n' "$PAGE" "$EXT" >&2
  sed 's/^/  /' "$TMP/missing" >&2
  exit 1
fi
printf 'Every component has a gallery page or a reason (%s files read).\n' "$(wc -l <"$TMP/files" | tr -d ' ')"
