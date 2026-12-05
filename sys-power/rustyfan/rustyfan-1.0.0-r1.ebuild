# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Snapshot: upstream has not tagged a 1.0.0 release; this commit is what
# was previously pinned via git-r3.
COMMIT="ee24def8148990645fad8a3c0f5b453a8409bc90"

# Minimum dev-lang/rust slot required by Cargo.toml (rust-version = "1.94");
# rust.eclass turns this into the versioned dependency and selects the slot.
RUST_MIN_VER="1.94.0"

CRATES="
	aho-corasick@1.1.4
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	bitflags@2.11.0
	block2@0.6.2
	cfg-if@1.0.4
	cfg_aliases@0.2.1
	clap@4.6.0
	clap_builder@4.6.0
	clap_derive@4.6.0
	clap_lex@1.1.0
	colorchoice@1.0.5
	ctrlc@3.5.2
	directories@6.0.0
	dirs-sys@0.5.0
	dispatch2@0.3.1
	equivalent@1.0.2
	getrandom@0.2.17
	hashbrown@0.16.1
	heck@0.5.0
	indexmap@2.13.0
	is_terminal_polyfill@1.70.2
	itoa@1.0.17
	lazy_static@1.5.0
	libc@0.2.183
	libredox@0.1.14
	log@0.4.29
	matchers@0.2.0
	memchr@2.8.0
	nix@0.31.2
	nu-ansi-term@0.50.3
	objc2-encode@4.1.0
	objc2@0.6.4
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	option-ext@0.2.0
	pin-project-lite@0.2.17
	proc-macro2@1.0.106
	quote@1.0.45
	redox_users@0.5.2
	regex-automata@0.4.14
	regex-syntax@0.8.10
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_json@1.0.149
	serde_spanned@1.0.4
	sharded-slab@0.1.7
	smallvec@1.15.1
	strsim@0.11.1
	syn@2.0.117
	thiserror-impl@2.0.18
	thiserror@2.0.18
	thread_local@1.1.9
	toml@1.0.6+spec-1.1.0
	toml_datetime@1.0.0+spec-1.1.0
	toml_parser@1.0.9+spec-1.1.0
	toml_writer@1.0.6+spec-1.1.0
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.23
	tracing@0.1.44
	unicode-ident@1.0.24
	utf8parse@0.2.2
	valuable@0.1.1
	wasi@0.11.1+wasi-snapshot-preview1
	windows-link@0.2.1
	windows-sys@0.61.2
	winnow@0.7.15
	zmij@1.0.21
"

inherit cargo

DESCRIPTION="A simple fan control daemon written in Rust"
HOMEPAGE="https://github.com/ScottESanDiego/rustyfan"
SRC_URI="
	https://github.com/ScottESanDiego/${PN}/archive/${COMMIT}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/${PN}-${COMMIT}"

# rustyfan itself plus the licenses of its statically linked crates.
LICENSE="MIT"
LICENSE+="
	MPL-2.0 Unicode-3.0
	|| ( Apache-2.0 Boost-1.0 )
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# Runtime logging goes through the OpenRC init script's logger.
RDEPEND="virtual/logger"

src_prepare() {
	cargo_src_prepare
	default
}

src_install() {
	cargo_src_install

	# OpenRC init script provided by upstream.
	newinitd "${S}/init.d/${PN}" "${PN}"

	# Example configuration, shipped for the user to copy and edit.
	keepdir /etc/${PN}
	insinto /etc/${PN}
	newins "${S}/etc/config.toml.example" config.toml.example
}

pkg_postinst() {
	elog "An example configuration file has been installed to:"
	elog "/etc/${PN}/config.toml.example"
	elog "Please copy and edit it to /etc/${PN}/config.toml to configure rustyfan."
	elog "The service will likely fail to start without a valid configuration."
}
