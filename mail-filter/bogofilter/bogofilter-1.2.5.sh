#!/bin/sh
source "../../common/init.sh"

get https://downloads.sourceforge.net/bogofilter/${P}.tar.xz
acheck

cd "${T}"

importpkg sys-libs/db

doconf --sysconfdir=/etc/bogofilter

make
make install DESTDIR="${D}"

finalize
