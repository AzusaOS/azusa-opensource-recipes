#!/bin/sh
source "../../common/init.sh"

get https://archive.xfce.org/src/xfce/libxfce4util/${PV%.*}/${P}.tar.bz2
acheck

cd "${T}"

importpkg dev-lang/vala
export VAPIGEN="/pkg/main/dev-lang.vala.core.${OS}.${ARCH}/bin/vapigen"

doconf --with-vendor-info=AZUSA --enable-introspection --enable-vala

make
make install DESTDIR="${D}"

finalize
