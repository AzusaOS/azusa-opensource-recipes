#!/bin/sh
source "../../common/init.sh"

get https://www.alsa-project.org/files/pub/lib/${P}.tar.bz2
acheck

cd "${T}"

doconf

make
make install DESTDIR="${D}"

finalize
