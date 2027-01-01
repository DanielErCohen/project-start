#!/bin/sh
# Tests for the checks this template ships: the color check, the gallery check and the kill-line check in verify.sh.
# Each one is seen to pass and seen to fail. Usage: sh tools/checks.test.sh. POSIX sh, no network.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd) || exit 2
TMP=$(mktemp -d "${TMPDIR:-/tmp}/ps-checks.XXXXXX") || exit 2
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT TERM
FAILS=0
RUNS=0

# expect NAME WANT-CODE WANT-TEXT COMMAND...: run, compare the exit code, look for the text in the output.
expect() {
  name=$1 want=$2 text=$3
  shift 3
  RUNS=$((RUNS + 1))
  "$@" >"$TMP/out" 2>&1
  rc=$?
  if [ "$rc" -ne "$want" ] || ! grep -qF -- "$text" "$TMP/out"; then
    FAILS=$((FAILS + 1))
    printf 'FAIL  %s (exit %s, wanted %s and "%s")\n' "$name" "$rc" "$want" "$text"
    sed 's/^/        /' "$TMP/out" | head -n 12
  fi
}

# --- the color check
P=$TMP/app
mkdir -p "$P/src/styles" "$P/src/screens" "$P/scripts"
(cd "$P" && git init -q .)
cp "$ROOT/modules/design/files/scripts/check-colors.sh" "$ROOT/modules/design/files/scripts/colors-allowed.txt" "$P/scripts/"
colors() { (cd "$P" && sh scripts/check-colors.sh); }
expect "no file to read fails" 1 "no file to read" colors
echo ':root { --ink: #1a2b3c; --veil: rgb(0 0 0 / 0.4); }' >"$P/src/styles/tokens.css"
expect "token file alone is no product code" 1 "no file to read" colors
cat >"$P/src/screens/home.tsx" <<'X'
// Ticket #123 and #4567: the old ink was #ABCDEF.
/* #FF0000 here,
   and #00FF00 here */
const a = <a href="#faq">{"&#039;"} see https://x.test/#abc</a>;
const b = { color: tokens.ink, id: "#12345", mask: "url(#fade)" };
document.querySelector("#feed"); // was #ff0000
const n = list.#add + 1;
X
cat >"$P/src/screens/list.ts" <<'X'
class Names {
  #add = 1;
  static #bed() { return this.#dad(1); }
}
X
cat >"$P/src/screens/page.html" <<'X'
<!-- the old ink was #ABCDEF,
     then #ff0000 -->
<p>Text</p>
X
cat >"$P/src/screens/old.scss" <<'X'
// was #ff0000
.a { margin: 0; } // and #00ff00
X
cat >"$P/src/screens/home.css" <<'X'
#add,
#face { color: var(--ink); }
.card:hover,
#bed
{ margin: 0; }
X
expect "clean code passes" 0 "5 files read" colors
for c in '#fff' '#1A2B3C' '#1a2b3c80' 'rgb(1, 2, 3)' 'rgba( 1 2 3 / .5)' 'hsl(10 20% 30%)' 'oklch(0.5 0.1 20)'; do
  printf 'const c = { color: "%s" };\n' "$c" >"$P/src/screens/bad.tsx"
  expect "typed $c fails" 1 "src/screens/bad.tsx:1" colors
done
printf '.a { color: #333; }\n' >"$P/src/screens/bad.css"
rm "$P/src/screens/bad.tsx"
expect "digits only count in a style sheet" 1 "src/screens/bad.css:1 #333" colors
printf '.a {\n  background:\n    linear-gradient(#abc, #def);\n}\n' >"$P/src/screens/bad.css"
expect "a value on its own line is seen" 1 "src/screens/bad.css:3 #def" colors
printf '.a {\n  background: linear-gradient(\n    #ff0000 0%%,\n    var(--b) 100%%\n  );\n}\n' >"$P/src/screens/bad.css"
expect "a gradient stop is no selector" 1 "src/screens/bad.css:3 #ff0000" colors
printf '.a {\n  background-image:\n    #ff0000,\n    none;\n}\n' >"$P/src/screens/bad.css"
expect "a value list is no selector" 1 "src/screens/bad.css:3 #ff0000" colors
rm "$P/src/screens/bad.css"
for c in '<input accept="image/*" />' 'const h = { Accept: "*/*" };' "const g = ['/*'];" 'const u = "https://x.test/*";'; do
  printf '%s\nconst c = "#ff0000";\n' "$c" >"$P/src/screens/bad.tsx"
  expect "a pattern in a string opens no comment: $c" 1 "src/screens/bad.tsx:2 #ff0000" colors
done
rm "$P/src/screens/bad.tsx"
echo 'const c = "#fff";' >"$P/src/screens/home.test.tsx"
echo 'const c = "#fff";' >"$P/src/screens/home.stories.tsx"
expect "tests and gallery pages are left out" 0 "5 files read" colors
echo 'const g = "#4285F4"; // the vendor sets this' >"$P/src/screens/vendor.tsx"
echo 'src/screens/vendor.tsx' >>"$P/scripts/colors-allowed.txt"
expect "an exception needs a reason" 1 "has no reason" colors
sed 's|^src/screens/vendor.tsx$|src/screens/vendor.tsx the vendor sets the button color|' "$P/scripts/colors-allowed.txt" >"$TMP/a" && cp "$TMP/a" "$P/scripts/colors-allowed.txt"
expect "an exception with a reason passes" 0 "No color typed" colors
echo 'const g = tokens.ink;' >"$P/src/screens/vendor.tsx"
expect "an exception that is out of date fails" 1 "types no color any more" colors

# --- the gallery check
G=$TMP/gal
mkdir -p "$G/scripts" "$G/src/components"
(cd "$G" && git init -q .)
cp "$ROOT/modules/design/files/scripts/check-gallery.sh" "$G/scripts/"
gallery() { (cd "$G" && sh scripts/check-gallery.sh); }
expect "no component fails" 1 "no component in" gallery
touch "$G/src/components/button.tsx" "$G/src/components/button.web.tsx" "$G/src/components/button.test.tsx"
expect "a missing page fails" 1 "src/components/button.tsx" gallery
touch "$G/src/components/button.stories.tsx"
expect "a page covers its platform files" 0 "2 files read" gallery
echo '// gallery: skip' >"$G/src/components/host.tsx"
expect "a skip needs a reason" 1 "src/components/host.tsx" gallery
echo '// gallery: skip draws nothing by itself' >"$G/src/components/host.tsx"
expect "a skip with a reason passes" 0 "Every component" gallery

# --- the checks run from scripts/check.sh once the module is there
C=$TMP/wired
(mkdir -p "$C" && cd "$C" && git init -q .)
sh "$ROOT/tools/install.sh" --target "$C" --code --modules design >/dev/null
gate() { (cd "$C" && sh scripts/check.sh); }
expect "the gate runs the color check" 1 "FAIL colors" gate
rm "$C/scripts/check-gallery.sh"
mkdir -p "$C/src"
echo 'export const a = 1;' >"$C/src/a.ts"
expect "the color check alone is no gate" 1 "No checks ran" gate

# --- the kill-line check
B=$TMP/brief
sh "$ROOT/tools/install.sh" --target "$B" >/dev/null
# The hook test takes minutes and has its own step; leave it out of these runs.
grep -v 'guard.test.sh' "$B/project/.installed" >"$TMP/l" && cp "$TMP/l" "$B/project/.installed"
kill_line() {
  sh "$ROOT/tools/verify.sh" --target "$B" | grep -E -A1 'kill line|read date has come' >"$TMP/k"
  cat "$TMP/k"
  ! grep -q '^FAIL' "$TMP/k"
}
head_='| Measure | Threshold | Source | Read date | If it passes | If it fails |
|---|---|---|---|---|---|'
brief() { printf '# X brief\n\n## Kill lines\n\n*How to write them, such as 2027-03-01.*\n\n%s\n' "$1" >"$B/project/brief.md"; }
expect "an unfilled brief is skipped" 0 "SKIP  every kill line has a read date" kill_line
brief "$head_
| return | 3 of 10 | log | 2099-03-01 | go on | stop |"
expect "a dated line passes" 0 "PASS  every kill line has a read date" kill_line
brief "$head_
| return | 3 of 10 | log | 2099-03-01 | go on | stop |
| pay | 1 of 10 | log | after launch | go on | stop |"
expect "a line without a day fails" 1 "| pay |" kill_line
brief "$head_
| return | 3 of 10 | log | 2001-03-01 | go on | stop |"
expect "a line that is due is noted" 0 "NOTE  a read date has come" kill_line
brief "$head_
| return | 3 of 10 | log since 2026-11-01 | after launch | go on | stop |"
expect "a day in another column is no read date" 1 "| return |" kill_line
brief "$head_
| return | 3 of 10 | log since 2001-11-01 | 2099-03-01 | go on | stop |"
expect "a day in another column is not due" 0 "PASS  no kill line is waiting" kill_line
brief "Baseline measured 2026-12-01.

$head_
| return | 3 of 10 | log | after launch | go on | stop |"
expect "a dated sentence does not cover an undated line" 1 "| return |" kill_line
brief "$head_
| return | 3 of 10 | log | after launch | go on | set a new read date |"
expect "a line that says read date is still read" 1 "| return |" kill_line
brief "| Measure | Read date |
|---|---|
| a \\| b | 2099-03-01 |"
expect "the read date is found by its heading" 0 "PASS  every kill line has a read date" kill_line
brief "One review on 2099-05-01 in place of kill lines."
expect "one dated review is enough" 0 "PASS  every kill line has a read date" kill_line
brief "One review once the first version is installed."
expect "a review without a day fails" 1 "no kill line and no dated review" kill_line
printf '# X brief\n' >"$B/project/brief.md"
expect "a brief with no section fails" 1 "has no Kill lines or Review section" kill_line

if [ "$FAILS" -gt 0 ]; then
  printf '%s of %s checks failed.\n' "$FAILS" "$RUNS"
  exit 1
fi
printf 'All %s cases passed.\n' "$RUNS"
