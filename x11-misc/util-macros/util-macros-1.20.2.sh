#!/bin/sh
source "../../common/init.sh"

get https://www.x.org/pub/individual/util/${P}.tar.xz

cd "${T}"

doconf --localstatedir=/var --disable-static

make install DESTDIR="${D}"

finalize
