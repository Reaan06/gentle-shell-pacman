#!/usr/bin/env bash
# Pone en PKGBUILD la versión indicada, si es más nueva que la que tiene.
#
#   scripts/actualizar.sh 0.1.41
set -euo pipefail
cd "$(dirname "$0")/.."

nueva="${1:?uso: $0 <version>}"
[[ "$nueva" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "::error::$nueva no es una versión estable X.Y.Z"; exit 1; }
actual="$(sed -n 's/^pkgver=//p' PKGBUILD)"
if [[ "$(printf '%s\n' "$actual" "$nueva" | sort -V | tail -n 1)" == "$actual" ]]; then
  echo "PKGBUILD ya está en $actual"
  exit 0
fi

repo="Gentleman-Programming/gentle-shell-gpui"
archivo="gentle-shell-gpui-$nueva-linux-x86_64.tar.gz"
sumas="$(curl -fsSL --retry 3 "https://github.com/$repo/releases/download/v$nueva/SHA256SUMS")"
binario="$(awk -v a="$archivo" '$2 == a {print $1}' <<< "$sumas")"
[[ "$binario" =~ ^[0-9a-f]{64}$ ]] || { echo "::error::SHA256SUMS no trae $archivo"; exit 1; }
licencia="$(curl -fsSL --retry 3 "https://raw.githubusercontent.com/$repo/v$nueva/LICENSE" | sha256sum | cut -d ' ' -f 1)"

mapfile -t viejas < <(grep -oE '[0-9a-f]{64}' PKGBUILD)
[[ ${#viejas[@]} -eq 2 ]] || { echo "::error::PKGBUILD debería tener dos sha256"; exit 1; }
sed -i -e "s/^pkgver=.*/pkgver=$nueva/" -e "s/^pkgrel=.*/pkgrel=1/" \
  -e "s/${viejas[0]}/$binario/" -e "s/${viejas[1]}/$licencia/" PKGBUILD
echo "PKGBUILD pasó de $actual a $nueva"
