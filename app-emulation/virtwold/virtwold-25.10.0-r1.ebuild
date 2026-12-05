# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

#
# Requires 'FEATURES="-network-sandbox"' to build, since 'go build' fetches
# modules from goproxy instead of vendored distfiles.  This is provided by
# the 'no-net-sandbox' entry for app-emulation/virtwold in package.env.
#

EAPI=9

inherit go-module

DESCRIPTION="Wake-on-LAN for libvirt based VMs"
HOMEPAGE="https://github.com/ScottESanDiego/virtwold"
SRC_URI="https://github.com/ScottESanDiego/virtwold/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

# virtwold itself plus the licenses of its statically linked Go dependencies.
LICENSE="Apache-2.0 BSD BSD-2 ISC MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="static"

# libpcap is needed at build time via cgo.
BDEPEND=">=dev-lang/go-1.25:="
DEPEND="net-libs/libpcap
	app-emulation/libvirt
	static? ( net-libs/libpcap[static-libs(+)] )"
RDEPEND="!static? ( net-libs/libpcap )
	app-emulation/libvirt"

# Go module downloads require network access during the build.
pkg_setup() {
	if has network-sandbox ${FEATURES}; then
		eerror "Go module downloads require network access during the build."
		eerror "Add this line to /etc/portage/package.env:"
		eerror "app-emulation/${PN} no-net-sandbox"
		eerror "The no-net-sandbox environment must set FEATURES=\"-network-sandbox\"."
		die "Disable network-sandbox for this package"
	fi
}

# -buildvcs=false: the release archive has no VCS repo, and go 1.27 errors
# out when stamping fails instead of skipping.
src_compile() {
	if use static; then
		CGO_ENABLED=1 ego build -buildvcs=false -a \
			-ldflags "-linkmode external -extldflags '-static -lpcap' -s" -o ${PN} || die
	else
		ego build -buildvcs=false -a -ldflags "-s" -o ${PN} || die
	fi
}

src_install() {
	dobin ${PN}
	newinitd "${S}/init-scripts/openrc/virtwold.initd" virtwold
	newconfd "${S}/init-scripts/openrc/virtwold.confd" virtwold
}
