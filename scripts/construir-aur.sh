#!/usr/bin/env bash
# Compila aur/PKGBUILD como lo haría quien lo instala desde AUR, y lo revisa.
# Corre como root dentro de un contenedor de Arch, con el repo en /repo y la
# salida en /salida, donde deja PKGBUILD y .SRCINFO:
#
#   docker run --rm -v "$PWD:/repo:ro" -v "$PWD/salida:/salida" archlinux:base-devel /repo/scripts/construir-aur.sh
set -euo pipefail

pacman -Syu --noconfirm --needed namcap desktop-file-utils
useradd --create-home armar
install -o armar -m 644 -t /home/armar /repo/aur/PKGBUILD
runuser -u armar -- bash -c 'cd ~ && makepkg --printsrcinfo > .SRCINFO'
# Solo base-devel y lo que declara la receta: así se nota si falta algo.
mapfile -t paquetes < <(awk '$1 == "depends" || $1 == "makedepends" {print $3}' /home/armar/.SRCINFO)
pacman -S --noconfirm --needed "${paquetes[@]}"

inicio=$SECONDS
runuser -u armar -- bash -c 'cd ~ && makepkg'
echo "Compilar tardó $(((SECONDS - inicio) / 60)) min con $(nproc) núcleos y usó $(du -sh /home/armar | cut -f 1) de disco"

paquete="$(echo /home/armar/*.pkg.tar.zst)"
namcap /home/armar/PKGBUILD "$paquete" | tee /tmp/namcap
if grep -q ' E: ' /tmp/namcap; then
  echo "::error::namcap encontró errores"
  exit 1
fi
pacman -U --noconfirm "$paquete"
for programa in gentle-shell-gpui gentle-shell-server; do
  if ldd "/usr/bin/$programa" | grep 'not found'; then
    echo "::error::a $programa le faltan bibliotecas: revisa depends en aur/PKGBUILD"
    exit 1
  fi
done
desktop-file-validate /usr/share/applications/gentle-shell-gpui.desktop
version="$(awk '$1 == "pkgver" {print $3}' /home/armar/.SRCINFO)"
[[ "$(gentle-shell-server version)" == *"$version"* ]] || { echo "::error::el binario no dice $version"; exit 1; }
if grep -c /home/armar /usr/bin/gentle-shell-gpui; then echo "::warning::el binario guarda rutas de compilación"; fi
pacman -Qi gentle-shell-gpui

install -m 644 -t /salida /home/armar/{PKGBUILD,.SRCINFO}
