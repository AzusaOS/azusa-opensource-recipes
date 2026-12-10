#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/clutter/1.26/${P}.tar.xz

importpkg zlib

cd "${T}"

# gcc 14+ made pointer/int mismatches errors
export CFLAGS="${CFLAGS} -O2 -fpermissive"

doconf --sysconfdir=/etc --enable-egl-backend --enable-evdev-input --enable-wayland-backend --enable-wayland-compositor --disable-introspection

make
make install DESTDIR="${D}"

finalize
