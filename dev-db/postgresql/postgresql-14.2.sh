#!/bin/sh
source "../../common/init.sh"

get https://ftp.postgresql.org/pub/source/v${PV}/${P}.tar.bz2
acheck

cd "${T}"

importpkg sys-libs/ncurses sys-libs/readline zlib

CFLAGS="-O2 -std=gnu17" doconf --enable-thread-safety

make
make install DESTDIR="${D}"
make install-docs DESTDIR="${D}"

finalize
