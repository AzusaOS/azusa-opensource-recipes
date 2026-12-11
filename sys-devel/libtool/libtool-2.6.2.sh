#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnu.org/gnu/libtool/${P}.tar.gz
acheck

cd "${T}"

# configure & build
doconf

make
make install DESTDIR="${D}"

finalize
