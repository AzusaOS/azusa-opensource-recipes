#!/bin/sh
source "../../common/init.sh"

get https://github.com/xiph/libao/archive/refs/tags/${PV}.tar.gz ${P}.tar.gz
acheck

cd "${S}"
aautoreconf

cd "${T}"

export CPPFLAGS="${CPPFLAGS} -D_GNU_SOURCE -include time.h"

doconf

make
make install DESTDIR="${D}"

finalize
