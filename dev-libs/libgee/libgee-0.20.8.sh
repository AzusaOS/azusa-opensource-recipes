#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/${PN}/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

# gcc 14+ made incompatible pointer types errors
export CFLAGS="${CFLAGS} -O2 -fpermissive"

doconf --enable-introspection VALAC="$(type -P false)"

make
make install DESTDIR="${D}"

finalize
