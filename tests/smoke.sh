#!/bin/sh
set -eu

SCAD=${SCAD:-wooden_thread_sleeve.scad}
OUT=${TMPDIR:-/tmp}/wooden-thread-sleeve-smoke-$$
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT HUP INT TERM

if ! command -v openscad >/dev/null 2>&1; then
  echo "SKIP: OpenSCAD is not installed" >&2
  exit 77
fi
if ! openscad --version >/dev/null 2>&1; then
  echo "SKIP: OpenSCAD exists but cannot run on this CPU/OS" >&2
  exit 77
fi

render() {
  name=$1; shift
  log="$OUT/$name.log"
  if ! openscad --export-format asciistl -o "$OUT/$name.stl" "$@" "$SCAD" >"$log" 2>&1; then
    cat "$log" >&2; exit 1
  fi
  test -s "$OUT/$name.stl"
  if grep -Eiq 'not closed|non.?manifold|manifold error|mesh is not valid' "$log"; then
    cat "$log" >&2; exit 1
  fi
}

render round-open -D 'exterior_shape="round"' -D 'end_style="open"' -D 'cap_style="flat"'
render hex-open-left -D 'exterior_shape="hex"' -D 'end_style="open"' -D 'cap_style="flat"' -D 'thread_direction="left"'
render round-flat -D 'exterior_shape="round"' -D 'end_style="closed"' -D 'cap_style="flat"'
render hex-flat-left -D 'exterior_shape="hex"' -D 'end_style="closed"' -D 'cap_style="flat"' -D 'thread_direction="left"'
render round-spherical -D 'exterior_shape="round"' -D 'end_style="closed"' -D 'cap_style="spherical"'
render hex-spherical-left -D 'exterior_shape="hex"' -D 'end_style="closed"' -D 'cap_style="spherical"' -D 'thread_direction="left"'
render rings -D 'mode="test_rings"' -D 'end_style="open"' -D 'cap_style="flat"' -D 'exterior_shape="round"'

# Each label tab is exported with its ring, and each ring is also independently printable.
for item in '0:0.3' '1:0.5' '2:0.7'; do
  i=${item%%:*}; value=${item#*:}
  render "ring-$i" -D 'mode="test_rings"' -D 'end_style="open"' -D 'cap_style="flat"' \
    -D "test_clearances=[$value]"
done

# The public arithmetic contract: +0.5 radius means +1.0 cavity diameter.
cat >"$OUT/arithmetic.scad" <<'EOF'
include <wooden_thread_sleeve.scad>
echo(str("CHECK=", 2*major_radius(0.5)-major_diameter, ",", 2*minor_radius(0.5)-minor_diameter));
EOF
cp "$SCAD" "$OUT/wooden_thread_sleeve.scad"
openscad -o "$OUT/arithmetic.echo" "$OUT/arithmetic.scad" >/dev/null 2>&1
grep -q 'CHECK=1,1' "$OUT/arithmetic.echo"

expect_fail() {
  name=$1; shift
  if openscad -o "$OUT/fail-$name.stl" "$@" "$SCAD" >"$OUT/fail-$name.log" 2>&1; then
    echo "Expected assertion failure: $name" >&2; exit 1
  fi
  grep -q 'ERROR: Assertion' "$OUT/fail-$name.log"
}
expect_fail diameters -D 'major_diameter=17' -D 'minor_diameter=18'
expect_fail profile -D 'crest_width=4' -D 'root_width=2'
expect_fail spherical-open -D 'end_style="open"' -D 'cap_style="spherical"'
expect_fail tall-dome -D 'dome_height=20'
expect_fail bad-chamfer -D 'entry_chamfer=20'
expect_fail empty-tests -D 'test_clearances=[]'

# Documentation assets: three focused non-empty panels and descriptive README
# alt text. The panels are cropped from a preserved 1792 px-wide source poster.
for png in docs/images/annotated-wooden-peg.png docs/images/thread-profile-measurement.png docs/images/sleeve-cutaway.png; do
  test -s "$png"
done
test -s docs/images/source/gemini-generated-guide-original.png
grep -q 'alt text' README.md

echo "PASS: 7 configurations, 3 isolated labeled rings, arithmetic, and 6 assertions"
