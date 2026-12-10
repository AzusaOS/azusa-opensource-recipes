#!/bin/sh
source "../../common/init.sh"

get https://github.com/silnrsi/graphite/releases/download/${PV}/${P}.tgz

cd "${P}"

# tests don't build with gcc 15 (missing <cstdint>) and need freetype
sed -i '/add_subdirectory(tests)/d' CMakeLists.txt

cd "${T}"

cmake -DCMAKE_INSTALL_PREFIX=/pkg/main/${PKG}.core.${PVRF} "${CHPATH}/${P}"

make
make install DESTDIR="${D}"

finalize
