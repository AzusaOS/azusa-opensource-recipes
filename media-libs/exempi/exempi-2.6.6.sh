#!/bin/sh
source "../../common/init.sh"

get https://libopenraw.freedesktop.org/download/${P}.tar.bz2

cd "${T}"

importpkg dev-libs/expat sys-libs/zlib

doconf --disable-static --disable-unittest

make
make install DESTDIR="${D}"

finalize
