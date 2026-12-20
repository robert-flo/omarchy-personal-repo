# Maintainer: Roberto Flores <robert-flo>
pkgname=ravn-webapps
pkgver=1.1.16
pkgrel=1
pkgdesc='Universal web application launchers, icons and runtime launcher for the RaVN workstation'
arch=('any')
url='https://github.com/robert-flo/ravn-webapps'
license=('MIT')
options=('!debug')
depends=('bash' 'hicolor-icon-theme')
optdepends=(
  'google-chrome: Google Chrome browser'
  'brave-bin: Brave browser'
  'chromium: Open source Chromium browser'
  'microsoft-edge-stable-bin: Microsoft Edge browser'
  'uwsm: Wayland Systemd Session Manager for app cgroup isolation'
)
source=(
  "${pkgname}-${pkgver}.tar.gz::${url}/archive/refs/tags/v${pkgver}.tar.gz"
)
sha256sums=(
  'b19ad11caccbf1990f3fafa5c8e2a0d3af131fd72a048bdaf66607b36b3bbd89'
)

package() {
  cd "${srcdir}/${pkgname}-${pkgver}"
  make DESTDIR="${pkgdir}" install
}
