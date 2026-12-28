# Maintainer: Reaan06 <https://github.com/Reaan06>
# Paquete de la comunidad, no oficial. Instala los binarios que publica Gentle Shell.
# scripts/actualizar.sh cambia pkgver, pkgrel y sha256sums en cada release.
pkgname=gentle-shell-gpui
pkgver=0.1.40
pkgrel=1
pkgdesc='Desktop app for Gentle Shell (unofficial community package, upstream binaries)'
arch=('x86_64')
url='https://github.com/Gentleman-Programming/gentle-shell-gpui'
license=('MIT')
depends=('cairo' 'glib2' 'glibc' 'gst-plugins-base-libs' 'gstreamer' 'gtk3' 'hicolor-icon-theme'
         'libgcc' 'libsoup3' 'libstdc++' 'libxcb' 'libxkbcommon' 'libxkbcommon-x11'
         'vulkan-icd-loader' 'webkit2gtk-4.1')
optdepends=('git: Git repository integration'
            'gst-plugins-good: WebM video backgrounds'
            'gst-libav: H.264 and HEVC video backgrounds'
            'xorg-xwayland: X11 integration on Wayland')
# Los paquetes de AUR instalan los mismos archivos.
conflicts=('gentle-shell-gpui-bin' 'gentle-shell-gpui-git')
options=('!strip' '!debug')
source=("$url/releases/download/v$pkgver/$pkgname-$pkgver-linux-x86_64.tar.gz"
        "LICENSE-$pkgver::https://raw.githubusercontent.com/Gentleman-Programming/gentle-shell-gpui/v$pkgver/LICENSE")
sha256sums=('92955b69b995caba441417457865ea5d3af2b311c251edee94a6b6b432c4c79d'
            '48c9cc4f0f48812c4efb17e1e335e90fa7f39b8d81fe36ebbfc261f7b9e128bc')

package() {
  install -Dm644 "LICENSE-$pkgver" "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
  cd "$pkgname-$pkgver"
  install -Dm755 gentle-shell-gpui gentle-shell-server -t "$pkgdir/usr/bin"
  install -Dm644 gentle-shell-gpui.desktop -t "$pkgdir/usr/share/applications"
  install -Dm644 gentle-shell-gpui.png "$pkgdir/usr/share/icons/hicolor/512x512/apps/$pkgname.png"
}
