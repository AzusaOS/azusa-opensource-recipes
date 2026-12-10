#!/bin/sh
source "../../common/init.sh"

get https://archive.xfce.org/src/apps/${PN}/${PV%.*}/${P}.tar.bz2
acheck

cd "${T}"

importpkg zlib

doconf

make
make install DESTDIR="${D}"

finalize
