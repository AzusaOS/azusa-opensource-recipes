#!/bin/sh
source "../../common/init.sh"

get https://linuxtv.org/downloads/${PN}/${P}.tar.gz
acheck

cd "${T}"

importpkg X libjpeg media-libs/mesa zlib

domeson -Dgtk=gtk3 -Dpython=no -Ddoc=false -Dbuild_tests=false -Dimagemagick=disabled -Dgraphicsmagick=enabled

finalize
