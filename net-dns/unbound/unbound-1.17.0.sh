#!/bin/sh
source "../../common/init.sh"

get https://www.unbound.net/downloads/${P}.tar.gz
acheck

cd "${T}"

doconf --sysconfdir=/etc --disable-static --with-pidfile=/var/run/unbound.pid --with-ssl=/pkg/main/dev-libs.openssl.dev.${OS}.${ARCH} --with-libexpat=/pkg/main/dev-libs.expat.dev.${OS}.${ARCH}

make
make install DESTDIR="${D}"

finalize
