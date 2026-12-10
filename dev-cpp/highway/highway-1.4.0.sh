#!/bin/sh
source "../../common/init.sh"

get https://github.com/google/highway/archive/refs/tags/${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

docmake -DHWY_SYSTEM_GTEST=ON -DBUILD_TESTING=OFF -DBUILD_SHARED_LIBS=ON

# libhwy.pc joins ${exec_prefix}/ with our absolute libdir
sed -i -e 's#libdir=${exec_prefix}//#libdir=/#' "${D}/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX/pkgconfig"/*.pc

finalize
