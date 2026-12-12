#!/bin/sh
source "../../common/init.sh"

get https://duktape.org/${P}.tar.xz
acheck

cd "${S}"

mv Makefile.sharedlibrary Makefile

DUKOPTS=(INSTALL_PREFIX="/pkg/main/${PKG}.core.${PVRF}" LIBDIR="/lib$LIB_SUFFIX" DESTDIR="${D}")
make "${DUKOPTS[@]}"
make install "${DUKOPTS[@]}"

# use our own .pc (pointing at the split dev/libs packages)
rm -rf "${D}/pkg/main/${PKG}.core.${PVRF}/lib$LIB_SUFFIX/pkgconfig"
makepkgconfig -lduktape

finalize
