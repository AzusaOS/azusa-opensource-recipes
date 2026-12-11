#!/bin/sh
source "../../common/init.sh"

MY_PV=0-r${PV#*_pre}
MY_P=${PN}-code-${MY_PV}-${PN}-trunk
get "https://sourceforge.net/code-snapshots/svn/d/do/dosbox/code-0/${MY_P}.zip"
acheck

importpkg libpng X media-libs/libglvnd media-libs/glu media-libs/alsa-lib media-libs/sdl2-net

cd "${S}"

aautoreconf

cd "${T}"

importpkg zlib

doconf

make
make install DESTDIR="${D}"

finalize
