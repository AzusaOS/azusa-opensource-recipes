#!/bin/sh
source "../../common/init.sh"

get https://download.sourceforge.net/libwpd/${P}.tar.xz
acheck

cd "${T}"

# gcc 15 no longer pulls these in transitively
export CXXFLAGS="${CXXFLAGS} -O2 -include cstdint -include algorithm"

doconf --disable-static --with-docs

make
make install DESTDIR="${D}"

finalize
