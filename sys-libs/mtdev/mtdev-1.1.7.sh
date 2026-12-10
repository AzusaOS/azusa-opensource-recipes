#!/bin/sh
source "../../common/init.sh"

get https://bitmath.org/code/mtdev/${P}.tar.bz2
acheck

cd "${T}"

doconf

make
make install DESTDIR="${D}"

finalize
