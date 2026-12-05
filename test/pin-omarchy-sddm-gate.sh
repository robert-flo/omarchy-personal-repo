#!/usr/bin/env bash
# Regression: omarchy-settings PKGBUILD must not enter the SDDM theme block when
# only default/sddm/hyprland.lua remains after the greetd migration.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../bin/lib/fetch-install-sidecar.sh
source "$ROOT/bin/lib/fetch-install-sidecar.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
f="$tmp/PKGBUILD"

cat >"$f" <<'EOF'
package() {
  if [[ -d default/sddm ]]; then
    cp -a default/sddm/omarchy "$pkgdir/usr/share/sddm/themes/"
    install -Dm644 default/sddm/hyprland.lua "$pkgdir/usr/share/sddm/hyprland.lua"
  fi
}
EOF

patch_settings_sddm_gate "$f"

grep -q 'if \[\[ -d default/sddm/omarchy \]\]' "$f" || {
  echo "RED: gate was not narrowed to default/sddm/omarchy"
  cat "$f"
  exit 1
}
grep -q 'if \[\[ -d default/sddm \]\]' "$f" && {
  echo "RED: old default/sddm gate still present"
  exit 1
}

# Idempotent when already narrowed.
patch_settings_sddm_gate "$f"
count="$(grep -c 'default/sddm/omarchy' "$f")"
[[ "$count" -eq 2 ]] || {
  echo "RED: expected one gate + one cp path mentioning omarchy, got $count"
  cat "$f"
  exit 1
}

echo "GREEN: SDDM gate narrowed for greetd-era sources"
