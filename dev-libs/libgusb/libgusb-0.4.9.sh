#!/bin/sh
source "../../common/init.sh"

get https://people.freedesktop.org/~hughsient/releases/${P}.tar.xz
acheck

cd "${T}"

# vapi off: old vapigen chokes on current gir doc:format
meson setup --prefix="/pkg/main/${PKG}.core.${PVRF}" -Ddocs=false -Dvapi=false "${CHPATH}/${P}"

ninja
DESTDIR="${D}" ninja install

finalize
