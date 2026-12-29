#!/usr/bin/env bash
# Sube a AUR el PKGBUILD y el .SRCINFO de <carpeta>, si son más nuevos que los
# publicados. Sirve también para la primera vez, con el repo de AUR vacío.
#
#   AUR_SSH_PRIVATE_KEY="$(cat llave)" scripts/publicar-aur.sh <carpeta>
#
# No ejecuta nada de lo que baja de AUR. Con AUR_REMOTE apuntando a un repo
# local se prueba sin tocar AUR.
set -euo pipefail
nuevo="$(cd "${1:?uso: $0 <carpeta>}" && pwd)"
raiz="$(cd "$(dirname "$0")/.." && pwd)"
remoto="${AUR_REMOTE:-ssh://aur@aur.archlinux.org/gentle-shell-gpui.git}"

campo() {
  awk -v nombre="$1" '$1 == nombre && $2 == "=" {print $3; exit}' "$2"
}
version() {
  echo "$(campo pkgver "$1")-$(campo pkgrel "$1")"
}

[[ "$(campo pkgbase "$nuevo/.SRCINFO")" == gentle-shell-gpui ]] || { echo "::error::.SRCINFO no es de gentle-shell-gpui"; exit 1; }
if grep -q USUARIO_DE_AUR "$nuevo/PKGBUILD"; then
  echo "::error::falta tu usuario de AUR en la línea Maintainer de aur/PKGBUILD"
  exit 1
fi

temporal="$(mktemp -d)"
trap 'rm -rf "$temporal"' EXIT
(umask 077 && printf '%s\n' "${AUR_SSH_PRIVATE_KEY:?falta el secreto AUR_SSH_PRIVATE_KEY}" > "$temporal/llave")
unset AUR_SSH_PRIVATE_KEY
# known_hosts trae la llave Ed25519 cuya huella publica https://aur.archlinux.org.
export GIT_SSH_COMMAND="ssh -F /dev/null -i '$temporal/llave' -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=30 -o StrictHostKeyChecking=yes -o UserKnownHostsFile='$raiz/aur/known_hosts'"

git clone --quiet "$remoto" "$temporal/aur"
cd "$temporal/aur"
quiero="$(version "$nuevo/.SRCINFO")"
if [[ -f .SRCINFO ]]; then
  tiene="$(version .SRCINFO)"
  if [[ "$(printf '%s\n' "$tiene" "$quiero" | sort -V | tail -n 1)" == "$tiene" ]]; then
    echo "AUR ya tiene $tiene"
    exit 0
  fi
elif git rev-parse --quiet --verify HEAD > /dev/null; then
  echo "::error::el repo de AUR tiene commits pero no .SRCINFO"
  exit 1
fi

install -m 644 -t . "$nuevo/PKGBUILD" "$nuevo/.SRCINFO"
git add PKGBUILD .SRCINFO
git -c user.name=Reaan06 -c user.email=231132982+Reaan06@users.noreply.github.com \
  commit --quiet --message "Gentle Shell $quiero"
git push --quiet origin HEAD:master
echo "Publicado en AUR: gentle-shell-gpui $quiero"
