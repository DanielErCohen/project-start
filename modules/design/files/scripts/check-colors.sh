#!/bin/sh
# Fails when a color is typed in product code outside the token files. Finds hex values (#fff, #1a2b3c, with or without
# alpha) and rgb(), hsl(), hwb(), lab(), lch(), oklab() and oklch() with a number inside. Comments, tests and gallery pages
# are left out. It does not see a named color such as "red", nor a color built at run time.
# A run that finds no file to read fails: a check that measured nothing has not passed.
# Run it from anywhere inside the repository: `sh scripts/check-colors.sh`. POSIX sh and awk, no network.
# > ADAPT: set the folders that hold product code and the files that may define colors, then delete this line.
set -u
SRC_DIRS="src app components"
TOKEN_FILES="src/styles/tokens.css"
EXTENSIONS="css scss ts tsx js jsx mjs vue svelte astro html"
ALLOWED="scripts/colors-allowed.txt"

die() {
  printf 'colors: %s\n' "$1" >&2
  exit 1
}

cd "$(git rev-parse --show-toplevel 2>/dev/null || echo .)" || die "cannot enter the repository"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/colors.XXXXXX") || die "cannot create a temp folder"
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT TERM

: >"$TMP/all"
for d in $SRC_DIRS; do
  [ -d "$d" ] || continue
  for e in $EXTENSIONS; do
    find "$d" -type d \( -name node_modules -o -name .git -o -name dist -o -name build \) -prune -o -type f -name "*.$e" -print >>"$TMP/all"
  done
done
grep -vE '\.(test|spec|stories)\.|/(__tests__|tests|generated)/' "$TMP/all" | sed 's|^\./||' | sort -u >"$TMP/files"
for t in $TOKEN_FILES; do
  grep -vxF -- "$t" "$TMP/files" >"$TMP/next"
  mv "$TMP/next" "$TMP/files"
done
[ -s "$TMP/files" ] || die "no file to read in: $SRC_DIRS (set SRC_DIRS in scripts/check-colors.sh)"

: >"$TMP/hits"
while IFS= read -r f; do
  awk -v file="$f" '
    BEGIN { css = (file ~ /\.(css|scss)$/); plain = (file ~ /\.css$/); fn = "(rgb|rgba|hsl|hsla|hwb|lab|lch|oklab|oklch)\\([ \t]*[0-9.]" }
    {
      line = $0
      # Comments: two slashes to the end of the line, and blocks, also over several lines. Outside a style sheet a
      # comment opens at the start or after a blank or a bracket, so that "image/*" and an address stay text.
      out = ""
      while (line != "") {
        if (inside != "") {
          p = index(line, inside)
          if (p == 0) break
          line = substr(line, p + length(inside)); inside = ""
          continue
        }
        if (!match(line, /\/\*|\/\/|<!--/)) { out = out line; break }
        mark = substr(line, RSTART, RLENGTH)
        out = out substr(line, 1, RSTART - 1); line = substr(line, RSTART + RLENGTH)
        opens = (out == "" || out ~ /[ \t{}(),;>]$/)
        if (mark == "<!--") inside = "-->"
        else if (mark == "/*" && (css || opens)) inside = "*/"
        else if (mark == "//" && !plain && opens && out !~ /url\([ \t]*$/) break
        else out = out mark
      }
      # In a style sheet a # before the opening brace, or on a line of selectors, is a name. A line inside brackets or
      # after "property:" is a value.
      if (css) {
        value = (depth > 0 || open)
        o = out; depth += gsub(/\(/, "", o) - gsub(/\)/, "", o)
        if (out ~ /:[ \t]*$/) open = 1
        if (out ~ /[;{}][ \t]*$/) { open = 0; depth = 0 }
        if (!value && out ~ /^[ \t]*[#.][^:;{]*$/) next
        p = index(out, "{")
        if (p > 0) out = substr(out, p + 1)
      }
      rest = out; before = ""
      while (match(rest, /#[0-9A-Fa-f]+/)) {
        hex = substr(rest, RSTART, RLENGTH); n = RLENGTH - 1
        prev = before substr(rest, 1, RSTART - 1); nextc = substr(rest, RSTART + RLENGTH, 1)
        ok = (n == 3 || n == 4 || n == 6 || n == 8) && nextc !~ /[A-Za-z0-9_-]/ && prev !~ /[A-Za-z0-9&\/]$/
        # #123 in code is most often a ticket number; href="#abc", url(#abc) and a selector point to a name; in a class,
        # #add is a private member.
        if (ok && !css && n <= 4 && hex ~ /^#[0-9]+$/) ok = 0
        if (ok && prev ~ /(href=|url\(|querySelector\(|querySelectorAll\(|closest\(|matches\()[{"\047`]*$/) ok = 0
        if (ok && !css && prev ~ /\.$/) ok = 0
        if (ok && !css && prev ~ /^[ \t]*((static|async|get|set|readonly)[ \t]+)*$/ && substr(rest, RSTART + RLENGTH) ~ /^[ \t]*[(=:?]/) ok = 0
        if (ok) print file ":" FNR " " hex
        before = prev hex; rest = substr(rest, RSTART + RLENGTH)
      }
      rest = tolower(out)
      while (match(rest, fn)) {
        prevc = RSTART > 1 ? substr(rest, RSTART - 1, 1) : ""
        if (prevc !~ /[a-z0-9_-]/) print file ":" FNR " " substr(rest, RSTART, RLENGTH) "...)"
        rest = substr(rest, RSTART + RLENGTH)
      }
    }
  ' "$f" >>"$TMP/hits"
done <"$TMP/files"

# The allowed list: a reason on every line, and no line that is out of date.
: >"$TMP/bad"
cp "$TMP/hits" "$TMP/left"
if [ -f "$ALLOWED" ]; then
  tr -d '\r' <"$ALLOWED" | grep -vE '^[[:space:]]*(#|$)' >"$TMP/allow"
  while IFS= read -r l; do
    p=${l%% *}
    why=${l#"$p"}
    case $why in *[!\ ]*) ;; *) printf '%s: %s has no reason\n' "$ALLOWED" "$p" >>"$TMP/bad" ;; esac
    awk -v p="$p" '{ q = (p ~ /\/$/) ? p : p ":"; if (index($0, q) != 1) print }' "$TMP/left" >"$TMP/next"
    awk -v p="$p" '{ q = (p ~ /\/$/) ? p : p ":"; if (index($0, q) == 1) { found = 1; exit } } END { exit !found }' "$TMP/hits" ||
      printf '%s: %s types no color any more, remove the line\n' "$ALLOWED" "$p" >>"$TMP/bad"
    mv "$TMP/next" "$TMP/left"
  done <"$TMP/allow"
fi

n=$(wc -l <"$TMP/files" | tr -d ' ')
if [ -s "$TMP/left" ] || [ -s "$TMP/bad" ]; then
  printf 'Colors typed outside the token files (%s). Use a token, or add the file to %s with a reason:\n' "$TOKEN_FILES" "$ALLOWED" >&2
  sed 's/^/  /' "$TMP/left" "$TMP/bad" >&2
  exit 1
fi
printf 'No color typed outside the token files (%s files read).\n' "$n"
