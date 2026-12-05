# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

#
# Requires 'FEATURES="-network-sandbox"' to build, since 'go build' fetches
# modules from goproxy instead of vendored distfiles.  This is provided by
# the 'no-net-sandbox' entry for mail-mta/gmail-api-client in package.env.
#
# Upstream moved from codeberg.org to GitHub, so this version fetches from
# GitHub again.
#

EAPI=9

inherit go-module

DESCRIPTION="MTA that uses the Google GMail API for submission"
HOMEPAGE="https://github.com/ScottESanDiego/gmail-api-client"
SRC_URI="https://github.com/ScottESanDiego/${PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

# gmail-api-client itself plus the licenses of its statically linked
# Go dependencies.
LICENSE="Apache-2.0 BSD BSD-2 ISC MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

BDEPEND=">=dev-lang/go-1.26"

# The merge-time 'mail' group ownership of the example config.
RDEPEND="acct-user/mail"

RESTRICT="mirror"

# Go module downloads require network access during the build.
pkg_setup() {
	if has network-sandbox ${FEATURES}; then
		eerror "Go module downloads require network access during the build."
		eerror "Add this line to /etc/portage/package.env:"
		eerror "mail-mta/${PN} no-net-sandbox"
		eerror "The no-net-sandbox environment must set FEATURES=\"-network-sandbox\"."
		die "Disable network-sandbox for this package"
	fi
}

# -buildvcs=false: the release archive has no VCS repo, and go 1.27 errors
# out when stamping fails instead of skipping.
src_compile() {
	ego build -buildvcs=false -ldflags "-s" -o gmail-api-transport \
		./cmd/gmail-api-transport || die
	ego build -buildvcs=false -ldflags "-s" -o gmail-api-transport-get-token \
		./cmd/gmail-api-transport-get-token || die
}

src_install() {
	dobin gmail-api-transport
	dobin gmail-api-transport-get-token

	# Upstream ships only an example configuration; install it for the
	# administrator to copy to config.json.
	insinto /etc/mail/gmail-api-transport
	newins config.json.example config.json.example
	fperms 0640 /etc/mail/gmail-api-transport/config.json.example
	fowners mail:mail /etc/mail/gmail-api-transport/config.json.example
}

pkg_postinst() {
	elog "Copy ${EROOT}/etc/mail/gmail-api-transport/config.json.example"
	elog "to config.json and fill in your Google API credentials."
}
