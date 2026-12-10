#!/bin/sh
source "../../common/init.sh"

get https://downloads.xvid.org/downloads/xvidcore-${PV}.tar.bz2

acheck

cd xvidcore/build/generic

# encoder.h typedefs bool, which C23 (gcc 15 default) rejects
export CFLAGS="${CFLAGS} -std=gnu17"

doconf

make
make install DESTDIR="${D}"

# remove static lib
rm "${D}/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX/libxvidcore.a"

finalize
