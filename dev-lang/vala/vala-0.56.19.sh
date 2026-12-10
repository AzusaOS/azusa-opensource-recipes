#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/vala/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

importpkg media-gfx/graphviz sys-devel/libtool

doconf

make
make install DESTDIR="${D}"

finalize
