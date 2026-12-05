# ebuild for Nuvoton NCT6687-R hardware monitoring driver

EAPI=8

inherit linux-mod-r1

DESCRIPTION="Nuvoton NCT6687-R module for Linux kernel"
HOMEPAGE="https://github.com/Fred78290/nct6687d"
COMMIT="0ee35ed9541bde22fe219305d1647b51ed010c5e"
SRC_URI="https://github.com/Fred78290/nct6687d/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-2"
SLOT=0
KEYWORDS="~amd64 ~x86"

src_compile() {
	local modlist=( nct6687 )
	local modargs=( KERNELDIR=${KERNEL_DIR} )
	cp "${FILESDIR}"/Makefile.gentoo "${S}"/Makefile || die
	linux-mod-r1_src_compile
}
