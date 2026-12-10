#!/bin/sh
source "../../common/init.sh"

get https://archive.apache.org/dist/${PN}/${P}.tar.bz2
acheck

cd "${T}"

# configure probes are not valid C23 (gcc 15 default)
export CFLAGS="${CFLAGS} -std=gnu17"

doconf

make
make install DESTDIR="${D}"

finalize
