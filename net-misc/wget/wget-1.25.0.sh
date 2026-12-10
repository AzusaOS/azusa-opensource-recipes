#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnu.org/gnu/${PN}/${P}.tar.gz
acheck

cd "${T}"

importpkg openssl

# configure & build
doconf --with-ssl=openssl --with-libssl-prefix=`realpath /pkg/main/dev-libs.openssl.dev.${OS}.${ARCH}/`

make
make install DESTDIR="${D}"

finalize
