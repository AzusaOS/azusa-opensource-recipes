#!/bin/sh
source "../../common/init.sh"

get https://anduin.linuxfromscratch.org/BLFS/bdb/${P}.tar.gz
acheck

cd "${P}"

sed -i 's/\(__atomic_compare_exchange\)/\1_db/' src/dbinc/atomic.h

cd "${T}"

# 2013 code: incompatible pointer types, rejected by gcc 14+
export CFLAGS="${CFLAGS} -std=gnu17 -fpermissive"
CONFPATH="${CHPATH}/${P}/dist/configure" doconf --enable-compat185 --enable-dbm --disable-static --enable-cxx

make
make install DESTDIR="${D}"

finalize
