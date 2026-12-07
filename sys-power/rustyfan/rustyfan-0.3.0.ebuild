# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Minimum dev-lang/rust slot required by Cargo.toml (rust-version = "1.100.0");
# rust.eclass turns this into the versioned dependency and selects the slot.
RUST_MIN_VER="1.100.0"

# Derived from the release Cargo.lock.
CRATES="
	aho-corasick@1.1.5
	anstream@1.0.1
	anstyle-parse@1.0.1
	anstyle-query@1.1.6
	anstyle-wincon@3.0.12
	anstyle@1.0.15
	bitflags@2.13.2
	block2@0.6.2
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	clap@4.6.10
	clap_builder@4.6.10
	clap_derive@4.6.9
	clap_lex@1.1.2
	colorchoice@1.0.6
	ctrlc@3.5.4
	directories@6.0.0
	dirs-sys@0.5.0
	dispatch2@0.3.1
	equivalent@1.0.3
	hashbrown@0.17.2
	heck@0.5.0
	indexmap@2.14.2
	is_terminal_polyfill@1.70.2
	itoa@1.0.19
	lazy_static@1.5.1
	libc@0.2.191
	libredox@0.1.25
	log@0.4.35
	matchers@0.2.0
	memchr@2.8.4
	nix@0.32.0
	nu-ansi-term@0.50.3
	objc2-encode@4.1.0
	objc2@0.6.5
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	option-ext@0.2.0
	pin-project-lite@0.2.19
	proc-macro2@1.0.107
	quote@1.0.47
	redox_users@0.5.3
	regex-automata@0.4.19
	regex-syntax@0.8.12
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.156
	serde_spanned@1.1.3
	sharded-slab@0.1.7
	smallvec@1.16.6
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.10
	thiserror-impl@2.0.21
	thiserror@2.0.21
	thread_local@1.1.10
	toml@1.2.3+spec-1.1.0
	toml_datetime@1.1.3+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.23
	tracing@0.1.44
	unicode-ident@1.0.27
	utf8parse@0.2.2
	valuable@0.1.1
	windows-link@0.101.0
	windows-link@0.2.1
	windows-sys@0.101.0
	windows-sys@0.61.2
	winnow@1.0.5
	zmij@1.0.23
"

inherit cargo systemd

DESCRIPTION="A simple fan control daemon written in Rust"
HOMEPAGE="https://github.com/ScottESanDiego/rustyfan"
SRC_URI="
	https://github.com/ScottESanDiego/${PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

# rustyfan itself plus the licenses of its statically linked crates.
LICENSE="
	MIT
	Apache-2.0
	MPL-2.0
	Unicode-3.0
	Unlicense
	ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# Runtime logging goes through the OpenRC init script's logger.
RDEPEND="virtual/logger"

src_install() {
	cargo_src_install

	# OpenRC init script provided by upstream.
	newinitd "${S}/init.d/${PN}" "${PN}"

	# Upstream ships no systemd unit; this mirrors the OpenRC script.
	systemd_newunit "${FILESDIR}/${PN}.service" "${PN}.service"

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
