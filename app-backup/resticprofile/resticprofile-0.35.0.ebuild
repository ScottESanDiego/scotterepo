# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit go-module

DESCRIPTION="Configuration profiles manager and scheduler for restic backup"
HOMEPAGE="https://github.com/creativeprojects/resticprofile"
SRC_URI="https://github.com/creativeprojects/resticprofile/archive/v${PV}.tar.gz -> ${P}.tar.gz"

# GPL-3 for resticprofile itself, plus the licenses of the statically linked
# Go dependencies (derived from the v0.35.0 dependency set).
LICENSE="GPL-3 Apache-2.0 BSD BSD-2 ISC MPL-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~riscv"
IUSE="selfupdate"

RDEPEND="app-backup/restic"
# go.mod requires go >= 1.27.3, newer than the go-module.eclass default.
BDEPEND=">=dev-lang/go-1.27.3:="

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
	local mytags
	use selfupdate || mytags="no_self_update"
	ego build -mod=readonly -trimpath -tags "${mytags}" \
		-ldflags "-s -w -X main.version=${PV}" -o resticprofile || die
}

src_test() {
	# Build the helper binaries the unit tests expect (see 'make test-helpers').
	local h
	for h in args echo crontab shell; do
		ego build -mod=readonly -o "build/test-${h}" "./testhelpers/${h}" || die
	done
	export TEST_HELPERS="${S}/build"

	local mytags
	use selfupdate || mytags="no_self_update"

	# Skip tests that do not work in the Portage build environment:
	# TestCurrentUser assumes an interactive uid and $HOME matching /etc/passwd,
	# which is not true for the portage build user; the rest need systemctl,
	# logind over dbus, or privileged ioprio_set.
	local -a skip=(
		TestCurrentUser
		TestRemovableSchedules
		TestCaffeinate
		TestCannotStartTwice
		TestStartProcessWithIOPriority
		TestInit
		TestSystemdInit
		TestReadingSystemdScheduled
		TestDisplaySystemdSchedules
		TestCloseHandlerRunsDaemonReload
		TestRemoveOnlyJob
	)
	# Shell completion is generated from the registered commands, so the
	# completion test expects the self-update command unless it is built out.
	use !selfupdate && skip+=(TestCompleter)

	local IFS='|'
	ego test -mod=readonly -tags "${mytags}" -skip "${skip[*]}" ./... || die
}

src_install() {
	dobin resticprofile
}

pkg_postinst() {
	elog "Create /etc/resticprofile/profiles.yaml (see the upstream examples at"
	elog "https://github.com/creativeprojects/resticprofile/tree/master/examples)."
	elog "resticprofile is not a daemon: schedules declared in the configuration"
	elog "are registered with the system scheduler, e.g."
	elog "  resticprofile --config /etc/resticprofile/profiles.yaml schedule --all"
	elog "On OpenRC hosts that means cron entries; on systemd hosts, systemd"
	elog "timers. See the upstream scheduling documentation."
}
