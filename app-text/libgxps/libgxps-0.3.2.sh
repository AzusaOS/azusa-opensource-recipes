#!/bin/sh
source "../../common/init.sh"

get https://download.gnome.org/sources/libgxps/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

importpkg zlib app-arch/libarchive x11-libs/cairo media-libs/freetype media-libs/lcms2 media-libs/libpng media-libs/libjpeg-turbo media-libs/tiff

domeson -Denable-test=false -Denable-gtk-doc=false -Denable-man=false

finalize
