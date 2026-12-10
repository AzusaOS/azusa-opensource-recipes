#!/bin/sh
source "../../common/init.sh"

MY_PN="libe-book"
MY_P="${MY_PN}-${PV}"
get https://download.sourceforge.net/${PN}/${MY_P}.tar.bz2
acheck

cd "${T}"

# uses TRUE, which ICU only defines on request since ICU 68
export CXXFLAGS="${CXXFLAGS} -O2 -DU_DEFINE_FALSE_AND_TRUE=1"

importpkg dev-libs/boost app-text/liblangtag

doconf --disable-static --disable-werror --with-tools --with-docs

make
make install DESTDIR="${D}"

finalize
