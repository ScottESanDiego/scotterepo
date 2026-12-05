# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

# Snapshot: the maintained fork carries local changes on top of upstream
# 2.04 and has not tagged a release for them; this commit is what was
# previously pinned via git-r3.
COMMIT="41704aa"

DESCRIPTION="An MP3 reorganizer"
HOMEPAGE="https://hydrogenaud.io/index.php/topic,32379.575.html"
SRC_URI="https://github.com/ScottESanDiego/${PN}/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

BDEPEND="dev-lang/ocaml[ocamlopt]"

src_compile() {
	emake CC="$(tc-getCC)" CFLAGS="${CFLAGS}"
}

src_install() {
	dobin ${PN}
}
