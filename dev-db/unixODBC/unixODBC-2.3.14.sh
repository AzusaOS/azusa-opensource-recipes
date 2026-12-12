#!/bin/sh
source "../../common/init.sh"

get https://www.unixodbc.org/${P}.tar.gz
acheck

cd "${T}"

CFLAGS="-O2 -std=gnu17" doconf --sysconfdir="/etc/${PN}" --disable-static --enable-iconv --enable-shared --disable-static --enable-drivers --enable-driverc --with-iconv-char-enc=UTF8 --with-iconv-ucode-enc=UTF16LE

make
make install DESTDIR="${D}"

finalize
