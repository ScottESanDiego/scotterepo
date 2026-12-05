# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Minimum dev-lang/rust slot needed by the locked crate set; rust.eclass
# turns this into the versioned dependency and selects the toolchain slot.
RUST_MIN_VER="1.100.0"

CRATES="
	adler2@2.0.1
	aho-corasick@1.1.5
	android_system_properties@0.1.7
	anstream@1.0.1
	anstyle@1.0.15
	anstyle-parse@1.0.1
	anstyle-query@1.1.6
	anstyle-wincon@3.0.12
	anyhow@1.0.105
	autocfg@1.5.1
	bitflags@2.13.2
	block-buffer@0.12.1
	bumpalo@3.20.4
	bytemuck@1.25.2
	byteorder-lite@0.1.0
	cc@1.12.0
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	chrono@0.4.45
	clap@4.6.10
	clap_builder@4.6.10
	clap_derive@4.6.9
	clap_lex@1.1.2
	colorchoice@1.0.6
	const-oid@0.10.3
	constant_time_eq@0.6.2
	core-foundation-sys@0.8.7
	cpufeatures@0.3.1
	crc32fast@1.5.6
	crypto-common@0.2.2
	digest@0.11.3
	equivalent@1.0.3
	fallible-iterator@0.3.0
	fallible-streaming-iterator@0.1.9
	fdeflate@0.3.7
	find-msvc-tools@0.1.16
	flate2@1.1.11
	futures-core@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	getrandom@0.4.3
	hashbrown@0.17.2
	heck@0.5.0
	hybrid-array@0.4.15
	iana-time-zone@0.1.65
	iana-time-zone-haiku@0.1.2
	image@0.25.10
	image-webp@0.2.5
	indexmap@2.14.2
	is_terminal_polyfill@1.70.2
	js-sys@0.3.107
	libc@0.2.191
	libsqlite3-sys@0.40.0
	log@0.4.35
	memchr@2.8.3
	miniz_oxide@0.8.9
	miniz_oxide@0.9.1
	moxcms@0.8.1
	nix@0.32.0
	num-traits@0.2.19
	once_cell_polyfill@1.70.2
	percent-encoding@2.3.2
	pin-project-lite@0.2.19
	pkg-config@0.3.34
	png@0.18.1
	proc-macro2@1.0.107
	pxfm@0.1.30
	quick-error@2.0.1
	quick-xml@0.42.0
	quote@1.0.47
	r-efi@6.0.0
	rbook@0.7.13
	regex@1.13.2
	regex-automata@0.4.19
	regex-syntax@0.8.12
	rusqlite@0.43.0
	rustversion@1.0.23
	same-file@1.0.6
	sha2@0.11.3
	shlex@2.0.1
	simd-adler32@0.3.10
	slab@0.4.12
	smallvec@1.16.6
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.10
	thiserror@2.0.21
	thiserror-impl@2.0.21
	typed-path@0.13.0
	typenum@1.20.1
	unicode-ident@1.0.27
	utf8parse@0.2.2
	uuid@1.29.3
	vcpkg@0.2.15
	walkdir@2.5.1
	wasm-bindgen@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-shared@0.2.130
	winapi-util@0.1.11
	windows-core@0.62.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-link@0.101.0
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.61.2
	windows-sys@0.101.0
	zeroize@1.9.2
	zeroize_derive@1.5.0
	zip@9.9.0
	zlib-rs@0.6.9
	zune-core@0.5.4
	zune-jpeg@0.5.15
"

inherit cargo

DESCRIPTION="CLI tool for managing Calibre and Calibre-Web libraries"
HOMEPAGE="https://github.com/ScottESanDiego/Calibre-Web-Helper"
SRC_URI="
	https://github.com/ScottESanDiego/Calibre-Web-Helper/archive/refs/tags/${PV}.tar.gz
		-> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/Calibre-Web-Helper-${PV}"

LICENSE="BSD-2"
# Licenses of the crates and bundled SQLite
LICENSE+=" Apache-2.0 MIT Unicode-3.0 ZLIB public-domain"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

src_configure() {
	cargo_src_configure --locked
}
