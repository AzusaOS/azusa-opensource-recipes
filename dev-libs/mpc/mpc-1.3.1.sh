#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnu.org/gnu/mpc/${P}.tar.gz
acheck

cd "${T}"

# configure & build
doconf --disable-static --with-mpfr-include=/pkg/main/dev-libs.mpfr.dev.${OS}.${ARCH}/include --with-mpfr-lib=`realpath /pkg/main/dev-libs.mpfr.libs.${OS}.${ARCH}/lib$LIB_SUFFIX` \
--with-gmp-include=`realpath /pkg/main/dev-libs.gmp.dev.${OS}.${ARCH}/include` --with-gmp-lib=`realpath /pkg/main/dev-libs.gmp.libs.${OS}.${ARCH}/lib$LIB_SUFFIX`

make
make install DESTDIR="${D}"

finalize
