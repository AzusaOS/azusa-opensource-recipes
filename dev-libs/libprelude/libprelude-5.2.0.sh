#!/bin/sh
source "../../common/init.sh"

get https://www.prelude-siem.org/pkg/src/${PV}/${P}.tar.gz
acheck

cd "${T}"

# gcc 14+ made implicit declarations / int-conversion errors
export CFLAGS="${CFLAGS} -O2 -fpermissive"

doconf --enable-easy-bindings --with-swig --without-lua --with-perl-installdirs=vendor --without-ruby --without-python2 --with-python3=/pkg/main/dev-lang.python.core.3.${OS}.${ARCH}/bin/python3

make
make install DESTDIR="${D}"

finalize
