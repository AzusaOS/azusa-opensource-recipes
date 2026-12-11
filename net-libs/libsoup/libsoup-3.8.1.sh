#!/bin/sh
source "../../common/init.sh"

get https://download.gnome.org/sources/libsoup/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

export VAPIGEN=vapigen-0.40
export VALAC=valac-0.40

meson --prefix="/pkg/main/${PKG}.core.${PVRF}" -Dvapi=disabled -Dgssapi=disabled -Dtls_check=false "${CHPATH}/${P}"

ninja
DESTDIR="${D}" ninja install

finalize
