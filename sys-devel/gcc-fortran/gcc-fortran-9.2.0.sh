#!/bin/sh
source "../../common/init.sh"

PN=gcc
P=$PN-$PV

get https://ftp.tsukuba.wide.ad.jp/software/gcc/releases/${P}/${P}.tar.xz
cd "${P}"
get https://distfiles.gentoo.org/distfiles/gcc-9.2.0-patches-5.tar.bz2
apatch patch/*.patch
acheck

PN=gcc-fortran
P=$PN-$PV

cd "${T}"

export SED=sed

# make sure gcc can find stuff like -lz
importpkg zlib

# configure & build
callconf --prefix=/pkg/main/${PKG}.core.${PVRF} --infodir=/pkg/main/${PKG}.doc.${PVRF}/info --mandir=/pkg/main/${PKG}.doc.${PVRF}/man --docdir=/pkg/main/${PKG}.doc.${PVRF}/gcc \
--libdir=/pkg/main/${PKG}.dev.${PVRF}/lib$LIB_SUFFIX --with-slibdir=/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX \
--with-gcc-major-version-only \
--enable-languages=fortran --disable-multilib --disable-bootstrap --disable-libmpx --with-system-zlib \
--with-mpfr-include=`realpath /pkg/main/dev-libs.mpfr.dev.${OS}.${ARCH}/include` --with-mpfr-lib=`realpath /pkg/main/dev-libs.mpfr.libs.${OS}.${ARCH}/lib$LIB_SUFFIX` \
--with-mpc-include=`realpath /pkg/main/dev-libs.mpc.dev.${OS}.${ARCH}/include` --with-mpc-lib=`realpath /pkg/main/dev-libs.mpc.libs.${OS}.${ARCH}/lib$LIB_SUFFIX` \
--with-gmp-include=`realpath /pkg/main/dev-libs.gmp.dev.${OS}.${ARCH}/include` --with-gmp-lib=`realpath /pkg/main/dev-libs.gmp.libs.${OS}.${ARCH}/lib$LIB_SUFFIX` \
--with-isl-include=`realpath /pkg/main/dev-libs.isl.dev.${OS}.${ARCH}/include` --with-isl-lib=`realpath /pkg/main/dev-libs.isl.libs.${OS}.${ARCH}/lib$LIB_SUFFIX`

make
make install DESTDIR="${D}"

ln -sv gcc "${D}/pkg/main/${PKG}.core.${PVRF}/bin/cc"

# do not use finalize because we depend on location of some files
archive
