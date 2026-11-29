# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
inherit git-r3 zig

DESCRIPTION="Three-way review and merge of files and directory trees"
HOMEPAGE="https://github.com/mazunki/triff"
EGIT_REPO_URI="https://github.com/mazunki/triff.git"

LICENSE="AGPL-3"
SLOT="0"
IUSE="compare-symlink merge-symlink"

RDEPEND="
	compare-symlink? ( !media-gfx/imagemagick )
	merge-symlink? ( !dev-vcs/rcs )
"

src_unpack() {
	git-r3_src_unpack
	zig_live_src_unpack
}

src_install() {
	zig_src_install
	if use compare-symlink; then
		dosym tri /usr/bin/compare
	fi
	if use merge-symlink; then
		dosym tri /usr/bin/merge
	fi
}
