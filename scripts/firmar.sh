#!/usr/bin/env bash
# Firma el paquete de <carpeta> y arma ahí la base de datos del repo de pacman.
# La llave privada llega en GPG_PRIVATE_KEY y no entra al contenedor de Arch.
#
#   GPG_PRIVATE_KEY=... scripts/firmar.sh <carpeta>
set -euo pipefail
raiz="$(cd "$(dirname "$0")/.." && pwd)"
cd "${1:?uso: $0 <carpeta>}"

GNUPGHOME="$(mktemp -d)"
publica="$(mktemp -d)"
export GNUPGHOME
trap 'gpgconf --kill gpg-agent; rm -rf "$GNUPGHOME" "$publica"' EXIT
gpg --batch --quiet --import <<< "${GPG_PRIVATE_KEY:?falta el secreto GPG_PRIVATE_KEY}"
unset GPG_PRIVATE_KEY

paquete="$(echo gentle-shell-gpui-*-x86_64.pkg.tar.zst)"
gpg --batch --yes --detach-sign "$paquete"
# La misma comprobación que hará pacman, con la llave pública que está en el repo.
gpg --batch --quiet --homedir "$publica" --import "$raiz/gentle-shell.asc"
gpg --batch --homedir "$publica" --verify "$paquete.sig" "$paquete"

docker run --rm --network=none --user "$(id -u):$(id -g)" -v "$PWD:/salida" -w /salida \
  archlinux:base-devel repo-add gentle-shell.db.tar.gz "$paquete"
# repo-add deja enlaces simbólicos y una release de GitHub solo guarda archivos.
for base in db files; do
  mv "gentle-shell.$base.tar.gz" "gentle-shell.$base.copia"
  rm -f "gentle-shell.$base"
  mv "gentle-shell.$base.copia" "gentle-shell.$base"
done
