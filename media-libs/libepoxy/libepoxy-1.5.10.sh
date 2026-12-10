#!/bin/sh
source "../../common/init.sh"

get https://github.com/anholt/libepoxy/archive/refs/tags/${PV}.tar.gz ${P}.tar.gz
acheck

importpkg x11 egl

cd "${T}"

meson --prefix="/pkg/main/${PKG}.core.${PVRF}" "${CHPATH}/${P}"

ninja
DESTDIR="${D}" ninja install

finalize
