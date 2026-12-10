#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/gmime/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

importpkg dev-libs/libassuan

# vala off: old vapigen chokes on current gir doc:format
doconf --disable-vala

make
make install DESTDIR="${D}"

finalize
