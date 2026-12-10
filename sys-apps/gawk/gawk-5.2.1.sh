#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnu.org/pub/gnu/${PN}/${P}.tar.xz
acheck

cd "${T}"

doconf --with-readline=`realpath /pkg/main/sys-libs.readline.dev.${OS}.${ARCH}` --with-mpfr=`realpath /pkg/main/dev-libs.mpfr.dev.${OS}.${ARCH}`

make
make install DESTDIR="${D}"

finalize
