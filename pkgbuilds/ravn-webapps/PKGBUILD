# Maintainer: Roberto Flores <robert-flo>
pkgname=ravn-webapps
pkgver=1.1.11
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
  '6ae90b24e1eb3fc1bafba421fba277e63115b8ac47282d0f8c98530d3c25c739'
)

package() {
  cd "${srcdir}/${pkgname}-${pkgver}"
  make DESTDIR="${pkgdir}" install
}
