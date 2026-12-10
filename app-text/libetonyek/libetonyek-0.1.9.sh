#!/bin/sh
source "../../common/init.sh"

get https://dev-www.libreoffice.org/src/libetonyek/${P}.tar.xz
acheck

cd "${T}"

# gcc 15 no longer pulls these in transitively
export CXXFLAGS="${CXXFLAGS} -O2 -include cstdint -include algorithm"

importpkg dev-libs/boost media-libs/glm app-text/liblangtag

doconf --disable-werror --with-mdds=1.4 --disable-static --with-docs

make
make install DESTDIR="${D}"

finalize
