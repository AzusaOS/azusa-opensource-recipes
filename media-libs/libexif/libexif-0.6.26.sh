#!/bin/sh
source "../../common/init.sh"

get https://github.com/libexif/libexif/releases/download/v${PV}/${P}.tar.bz2
acheck

cd "${T}"

doconf --disable-static

make
make install DESTDIR="${D}"

finalize
