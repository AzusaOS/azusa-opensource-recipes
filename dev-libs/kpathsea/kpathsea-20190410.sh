#!/bin/sh
source "../../common/init.sh"

doget() {
	local CATEGORY=app-text
	local PN=texlive-core
	get https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/${PV:0:4}/texlive-${PV}-source.tar.xz
}

doget
acheck

# configure probes are not valid C23 (gcc 15 default)
export CFLAGS="${CFLAGS} -std=gnu17 -fpermissive"
# glibc has them; the link check fails for unrelated reasons with gcc 15
export kpse_cv_have_snfuncs=yes

cd "texlive-${PV}-source/texk/kpathsea"

doconf

make
make install DESTDIR="${D}"

finalize
