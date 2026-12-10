#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/libgsf/1.14/${P}.tar.xz

cd "${T}"

importpkg zlib dev-libs/libxml2 dev-libs/glib

doconf --disable-static

make
make install DESTDIR="${D}"

finalize
