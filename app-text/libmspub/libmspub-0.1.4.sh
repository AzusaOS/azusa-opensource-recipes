#!/bin/sh
source "../../common/init.sh"

get https://dev-www.libreoffice.org/src/libmspub/${P}.tar.xz
acheck

cd "${T}"

# gcc 15 no longer pulls these in transitively
export CXXFLAGS="${CXXFLAGS} -O2 -include cstdint -include algorithm"

importpkg dev-libs/boost

doconf --disable-werror --disable-static

make
make install DESTDIR="${D}"

finalize
