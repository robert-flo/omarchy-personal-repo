#!/usr/bin/env bash
# Shared by bin/pin-omarchy and test/pin-omarchy-install-sidecar.sh.
# Si el PKGBUILD declara install='…', baja ese sidecar desde la misma base raw.
# Genérico a propósito: upstream puede añadir .install a cualquier paquete del par
# (como omarchy.install en 2026-12-03) sin que auto-pin vuelva a romperse.

fetch_install_sidecar() {
  local pkgdir="$1" base_url="$2"
  local f="$pkgdir/PKGBUILD" inst
  [[ -f "$f" ]] || { echo "FAIL: no PKGBUILD en $pkgdir"; return 1; }
  inst="$(awk -F"'" '/^install=/{print $2; exit}' "$f")"
  [[ -z "$inst" ]] && return 0
  if [[ "$inst" == */* || "$inst" == .* ]]; then
    echo "FAIL: install= sospechoso (path no plano): $inst"
    return 1
  fi
  curl -fsSL -o "$pkgdir/$inst" "${base_url%/}/$inst" \
    || { echo "FAIL: no pude bajar $inst desde ${base_url%/}/$inst"; return 1; }
  [[ -f "$pkgdir/$inst" && -s "$pkgdir/$inst" ]] \
    || { echo "FAIL: $inst vacío o ausente tras la descarga en $pkgdir"; return 1; }
}
