#!/bin/sh
source "../../common/init.sh"

get https://github.com/libexpat/libexpat/releases/download/R_${PV//./_}/${P}.tar.bz2
acheck

cd "${T}"

doconf

make
make install DESTDIR="${D}"

# the CMake config derives include dirs from its own location (the libs
# package), but headers live in the dev package
sed -i -e "s#\${_IMPORT_PREFIX}/include#/pkg/main/${PKG}.dev.${PVRF}/include#g" \
	"${D}/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX"/cmake/expat-*/*.cmake

finalize
