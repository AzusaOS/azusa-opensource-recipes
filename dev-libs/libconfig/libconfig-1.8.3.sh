#!/bin/sh
source "../../common/init.sh"

get https://github.com/hyperrealm/${PN}/archive/v${PV}.tar.gz
acheck

cd "${P}"

autoreconf

cd "${T}"

# generated parser uses K&R-style prototypes, invalid in C23 (gcc 15 default)
export CFLAGS="${CFLAGS} -std=gnu17"

doconf

make
make install DESTDIR="${D}"

finalize
