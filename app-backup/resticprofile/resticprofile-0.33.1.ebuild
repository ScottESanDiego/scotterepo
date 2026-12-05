# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

#
# Requires 'FEATURES="-network-sandbox"' to build, since 'go build' fetches
# modules from goproxy instead of vendored distfiles.  This is provided by
# the 'no-net-sandbox' entry for app-backup/resticprofile in package.env.
#

EAPI=9

inherit go-module

DESCRIPTION="Configuration profiles manager and scheduler for restic backup"
HOMEPAGE="https://github.com/creativeprojects/resticprofile"
SRC_URI="https://github.com/creativeprojects/resticprofile/archive/v${PV}.tar.gz -> ${P}.tar.gz"

# resticprofile itself plus the licenses of its statically linked Go
# dependencies.
LICENSE="GPL-3 Apache-2.0 BSD BSD-2 ISC MPL-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="app-backup/restic"

# go.mod requires go >= 1.26.2
BDEPEND=">=dev-lang/go-1.26.2:="

RESTRICT="mirror"

# Go module downloads require network access during the build.
pkg_setup() {
	if has network-sandbox ${FEATURES}; then
		eerror "Go module downloads require network access during the build."
		eerror "Add this line to /etc/portage/package.env:"
		eerror "app-backup/${PN} no-net-sandbox"
		eerror "The no-net-sandbox environment must set FEATURES=\"-network-sandbox\"."
		die "Disable network-sandbox for this package"
	fi
}

src_compile() {
	ego build -trimpath -ldflags "-s -w" || die
}

src_test() {
	ego test ./... || die "test failed"
}

src_install() {
	dobin resticprofile
}
