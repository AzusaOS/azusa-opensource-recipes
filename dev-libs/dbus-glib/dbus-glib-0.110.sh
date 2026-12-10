#!/bin/sh
source "../../common/init.sh"

get https://dbus.freedesktop.org/releases/dbus-glib/${P}.tar.gz

cd "${T}"

# uses bool as an identifier, invalid in C23 (gcc 15 default)
export CFLAGS="${CFLAGS} -std=gnu17"

importpkg dev-libs/expat

doconf --sysconfdir=/etc --disable-static

make
make install DESTDIR="${D}"

finalize
