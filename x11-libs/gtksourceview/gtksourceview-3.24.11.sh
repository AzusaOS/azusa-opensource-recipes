#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/${PN}/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

# gcc 14+ made incompatible pointer types errors
export CFLAGS="${CFLAGS} -O2 -fpermissive"

importpkg zlib

# vala off: old vapigen chokes on current gir doc:format
doconf --enable-gtk-doc --disable-vala

make
make install DESTDIR="${D}"

finalize
