#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/rarian/0.8/${P}.tar.bz2
acheck

cd "${T}"

importpkg dev-libs/tinyxml2

doconf --disable-static --localstatedir=/var

make
make install DESTDIR="${D}"

finalize
