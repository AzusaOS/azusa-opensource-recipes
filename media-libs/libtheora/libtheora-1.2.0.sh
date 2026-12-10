#!/bin/sh
source "../../common/init.sh"

get https://github.com/xiph/theora/archive/refs/tags/v${PV}.tar.gz ${P}.tar.gz
acheck

cd "${S}"
aautoreconf

cd "${T}"

doconf --disable-static --disable-oggtest --disable-vorbistest --disable-sdltest --disable-examples

make
make install DESTDIR="${D}"

finalize
