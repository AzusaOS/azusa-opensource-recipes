#!/bin/sh
source "../../common/init.sh"

get https://files.libburnia-project.org/releases/${P}.tar.gz
acheck

cd "${T}"

# gcc 14+ made incompatible pointer types errors
export CFLAGS="${CFLAGS} -O2 -fpermissive"

doconf

make
make install DESTDIR="${D}"

finalize
