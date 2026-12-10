#!/bin/sh
source "../../common/init.sh"

get https://github.com/AcademySoftwareFoundation/openexr/archive/v${PV}.tar.gz
acheck

# gcc 15: IlmImf uses uint*_t without <cstdint>
sed -i '1i #include <cstdint>' "${S}"/OpenEXR/IlmImf/*.cpp

cd "${T}"

importpkg zlib

CMAKEOPTS=(
	-DBUILD_TESTING=OFF
	-DILMBASE_BUILD_BOTH_STATIC_SHARED=ON
	-DILMBASE_ENABLE_LARGE_STACK=ON
	-DILMBASE_INSTALL_PKG_CONFIG=ON
)

docmake "${CMAKEOPTS[@]}"

# fix the pkgconfig files
sed -i -e 's#libdir=${exec_prefix}//#libdir=/#' "${D}/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX/pkgconfig"/*.pc

finalize
