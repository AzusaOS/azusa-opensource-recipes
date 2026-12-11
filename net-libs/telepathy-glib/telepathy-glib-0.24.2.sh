#!/bin/sh
source "../../common/init.sh"

get https://telepathy.freedesktop.org/releases/telepathy-glib/${P}.tar.gz

cd "${T}"

export CFLAGS="${CFLAGS} -O2 -fpermissive"

doconf --disable-vala-bindings --disable-static

make
make install DESTDIR="${D}"

finalize
