#!/usr/bin/env bash
# Shared by bin/pin-omarchy and its regression tests.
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

# Tras greetd, el árbol puede conservar default/sddm/hyprland.lua sin el tema
# default/sddm/omarchy. El PKGBUILD de omacom aún entra con -d default/sddm y
# rompe en cp. Estrechar el gate al tema real (idempotente si upstream ya lo hizo).
patch_settings_sddm_gate() {
  local f="$1"
  [[ -f "$f" ]] || { echo "FAIL: no PKGBUILD en $f"; return 1; }
  grep -q 'default/sddm' "$f" || return 0
  sed -i 's|if \[\[ -d default/sddm \]\]|if [[ -d default/sddm/omarchy ]]|' "$f"
  if grep -q 'if \[\[ -d default/sddm \]\]' "$f"; then
    echo "FAIL: no pude estrechar el gate SDDM en $f"
    return 1
  fi
}
