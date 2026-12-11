#!/bin/sh
source "../../common/init.sh"

get https://ftp.riken.jp/net/apache/apr/${P}.tar.bz2
acheck

cd "${T}"

importpkg sys-libs/libxcrypt

doconf --with-apr=`realpath /pkg/main/dev-libs.apr.core.${OS}.${ARCH}` --with-expat=`realpath /pkg/main/dev-libs.expat.dev.${OS}.${ARCH}`

make CPPFLAGS="${CPPFLAGS} -include crypt.h"
make install DESTDIR="${D}"

finalize
