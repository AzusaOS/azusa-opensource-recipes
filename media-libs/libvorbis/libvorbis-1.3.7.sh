#!/bin/sh
source "../../common/init.sh"

get https://downloads.xiph.org/releases/vorbis/${P}.tar.xz
acheck

cd "${T}"

doconf

make
make install DESTDIR="${D}"

finalize
