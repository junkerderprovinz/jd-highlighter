#!/bin/sh
set -eu
. "$(dirname "$0")/../lib/accent.sh"
[ "$(accent_fg '#ffee00')" = "#161616" ] || { echo "FAIL: yellow -> dark fg"; exit 1; }
[ "$(accent_fg '#4589ff')" = "#f4f4f4" ] || { echo "FAIL: blue -> light fg"; exit 1; }
[ "$(accent_fg 'ffee00')"  = "#161616" ] || { echo "FAIL: no-hash accepted"; exit 1; }
TMP=$(mktemp)
TMPJ=$(mktemp)
trap 'rm -f "$TMP" "$TMPJ"' EXIT
render_properties "$(dirname "$0")/../theme/flatlaf/FlatDarkLaf.properties.tmpl" '#ffee00' "$TMP"
grep -Eq '^@accentColor +=  ?#ffee00$' "$TMP" || { echo "FAIL: accent not substituted"; exit 1; }
grep -Eq '^TabbedPane.selectedForeground +=  ?#161616$' "$TMP" || { echo "FAIL: accent-fg not substituted"; exit 1; }
! grep -q '@@' "$TMP" || { echo "FAIL: leftover token"; exit 1; }
render_properties "$(dirname "$0")/../theme/cfg/laf/FlatDarkLaf.json" '#4589ff' "$TMPJ"
grep -q '"colorfortablemouseoverrowbackground": "#ff4589ff"' "$TMPJ" || { echo "FAIL: accent not in the colour JSON"; exit 1; }
grep -q '"colorfortablemouseoverrowforeground": "#fff4f4f4"' "$TMPJ" || { echo "FAIL: accent-fg not in the colour JSON"; exit 1; }
! grep -q '@@' "$TMPJ" || { echo "FAIL: leftover token in the colour JSON"; exit 1; }
# The inline rename editor sits on the selected row, so selected text needs its own colour.
for laf in FlatDarkLaf FlatLightLaf; do
  render_properties "$(dirname "$0")/../theme/flatlaf/$laf.properties.tmpl" '#ffee00' "$TMP"
  row=$(sed -n 's/.*"colorfortableselectedrowsbackground": "#ff\([0-9a-fA-F]*\)".*/#\1/p' "$(dirname "$0")/../theme/cfg/laf/$laf.json")
  sel=$(sed -n 's/^TextField.selectionBackground *= *//p' "$TMP")
  [ -n "$sel" ] && [ "$sel" != "$row" ] || { echo "FAIL: $laf text selection matches the selected row"; exit 1; }
done
echo "ALL PASS"
