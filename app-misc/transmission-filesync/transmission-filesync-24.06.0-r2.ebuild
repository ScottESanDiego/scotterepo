# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

#
# Requires 'FEATURES="-network-sandbox"' to build, since 'go build' fetches
# modules from goproxy instead of vendored distfiles.  This is provided by
# the 'no-net-sandbox' entry for app-misc/transmission-filesync in package.env.
#

EAPI=9

inherit go-module

DESCRIPTION="Remove files from a directory if they aren't actively used by Transmission"
HOMEPAGE="https://github.com/ScottESanDiego/transmission-filesync"
SRC_URI="https://github.com/ScottESanDiego/transmission-filesync/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

# transmission-filesync itself plus the licenses of its statically linked
# Go dependencies.
LICENSE="Apache-2.0 BSD BSD-2 ISC MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# go.mod requires go >= 1.24
BDEPEND=">=dev-lang/go-1.24"

RESTRICT="mirror"

# Go module downloads require network access during the build.
pkg_setup() {
	if has network-sandbox ${FEATURES}; then
		eerror "Go module downloads require network access during the build."
		eerror "Add this line to /etc/portage/package.env:"
		eerror "app-misc/${PN} no-net-sandbox"
		eerror "The no-net-sandbox environment must set FEATURES=\"-network-sandbox\"."
		die "Disable network-sandbox for this package"
	fi
}

# -buildvcs=false: the release archive has no VCS repo, and go 1.27 errors
# out when stamping fails instead of skipping.
src_compile() {
	ego build -buildvcs=false -ldflags "-s" -o ${PN} || die
}

src_install() {
	dobin ${PN}
}
