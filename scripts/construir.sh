#!/usr/bin/env bash
# Construye el paquete y comprueba que se instala. Corre como root dentro de un
# contenedor de Arch, con el repo en /repo y la salida en /salida:
#
#   docker run --rm -v "$PWD:/repo:ro" -v "$PWD/salida:/salida" archlinux:base-devel /repo/scripts/construir.sh
set -euo pipefail

pacman -Syu --noconfirm
useradd --create-home armar
install -o armar -m 644 -t /home/armar /repo/PKGBUILD
# --nodeps: solo empaqueta binarios. Las dependencias las prueba pacman -U.
runuser -u armar -- bash -c 'cd ~ && makepkg --nodeps'

pacman -U --noconfirm /home/armar/*.pkg.tar.zst
for programa in gentle-shell-gpui gentle-shell-server; do
  if ldd "/usr/bin/$programa" | grep 'not found'; then
    echo "::error::a $programa le faltan bibliotecas: revisa depends en PKGBUILD"
    exit 1
  fi
done
version="$(sed -n 's/^pkgver=//p' /repo/PKGBUILD)"
[[ "$(gentle-shell-server version)" == *"$version"* ]] || { echo "::error::el binario no dice $version"; exit 1; }

install -m 644 -t /salida /home/armar/*.pkg.tar.zst
