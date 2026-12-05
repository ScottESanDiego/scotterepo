# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

#
# Requires 'FEATURES="-network-sandbox"' to build, since 'go build' fetches
# modules from goproxy instead of vendored distfiles.  This is provided by
# the 'no-net-sandbox' entry for www-apps/gotty in package.env.
#

EAPI=9

inherit go-module

DESCRIPTION="A simple command line tool that turns your CLI tools into web applications"
HOMEPAGE="https://github.com/sorenisanerd/gotty"
SRC_URI="https://github.com/sorenisanerd/gotty/archive/v${PV}.tar.gz -> ${P}.tar.gz"

# gotty itself plus the licenses of its statically linked Go dependencies.
LICENSE="MPL-2.0 Apache-2.0 BSD BSD-2 MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

BDEPEND=">=dev-lang/go-1.21"

RESTRICT="mirror"

# Go module downloads require network access during the build.
pkg_setup() {
	if has network-sandbox ${FEATURES}; then
		eerror "Go module downloads require network access during the build."
		eerror "Add this line to /etc/portage/package.env:"
		eerror "www-apps/${PN} no-net-sandbox"
		eerror "The no-net-sandbox environment must set FEATURES=\"-network-sandbox\"."
		die "Disable network-sandbox for this package"
	fi
}

# -buildvcs=false: the release archive has no VCS repo, and go 1.27 errors
# out when stamping fails instead of skipping.
src_compile() {
	ego build -buildvcs=false -ldflags "-s -X main.Version=${PV}" -o gotty || die
}

src_install() {
	dobin gotty
}
