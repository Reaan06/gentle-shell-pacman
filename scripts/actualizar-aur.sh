#!/usr/bin/env bash
# Pone en aur/PKGBUILD la versión indicada, si es más nueva que la que tiene.
#
#   scripts/actualizar-aur.sh 0.1.41
set -euo pipefail
cd "$(dirname "$0")/../aur"

nueva="${1:?uso: $0 <version>}"
[[ "$nueva" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "::error::$nueva no es una versión estable X.Y.Z"; exit 1; }
actual="$(sed -n 's/^pkgver=//p' PKGBUILD)"
if [[ "$(printf '%s\n' "$actual" "$nueva" | sort -V | tail -n 1)" == "$actual" ]]; then
  echo "aur/PKGBUILD ya está en $actual"
  exit 0
fi

codigo="$(curl -fsSL --retry 3 "https://github.com/Gentleman-Programming/gentle-shell-gpui/archive/refs/tags/v$nueva.tar.gz" | sha256sum | cut -d ' ' -f 1)"
sed -i -e "s/^pkgver=.*/pkgver=$nueva/" -e "s/^pkgrel=.*/pkgrel=1/" \
  -e "s/^sha256sums=.*/sha256sums=('$codigo')/" PKGBUILD
echo "aur/PKGBUILD pasó de $actual a $nueva"
