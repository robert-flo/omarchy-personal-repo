#!/usr/bin/env bash
# Regression: fetch_install_sidecar must pull every install='…' sidecar, for any
# package name — not only omarchy-settings. Auto-pin broke on 2026-12-03 when
# upstream added omarchy.install and pin-omarchy only fetched the settings one.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../bin/lib/fetch-install-sidecar.sh
source "$ROOT/bin/lib/fetch-install-sidecar.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

remote="$tmp/remote/omarchy"
localdir="$tmp/local/omarchy"
mkdir -p "$remote" "$localdir"

cat >"$remote/PKGBUILD" <<'EOF'
pkgname='omarchy'
pkgver=9.9.9
pkgrel=1
install='omarchy.install'
EOF
cat >"$remote/omarchy.install" <<'EOF'
post_install() { :; }
EOF

# Local tree has the PKGBUILD but is missing the sidecar (the Auto-pin failure mode).
cp "$remote/PKGBUILD" "$localdir/PKGBUILD"
[[ ! -e "$localdir/omarchy.install" ]]

fetch_install_sidecar "$localdir" "file://$remote"

[[ -f "$localdir/omarchy.install" ]] || {
  echo "RED: omarchy.install was not fetched"
  exit 1
}
grep -q 'post_install' "$localdir/omarchy.install" || {
  echo "RED: fetched install sidecar content mismatch"
  exit 1
}

# No install= → no-op, must not fail.
mkdir -p "$tmp/local/plain"
echo "pkgname='plain'" >"$tmp/local/plain/PKGBUILD"
fetch_install_sidecar "$tmp/local/plain" "file://$tmp/remote/missing-is-ok"

# Path traversal in install= must be rejected.
mkdir -p "$tmp/local/bad"
printf "install='../evil.install'\n" >"$tmp/local/bad/PKGBUILD"
if fetch_install_sidecar "$tmp/local/bad" "file://$remote" 2>/dev/null; then
  echo "RED: path traversal in install= was accepted"
  exit 1
fi

echo "GREEN: fetch_install_sidecar covers omarchy-style install sidecars"
