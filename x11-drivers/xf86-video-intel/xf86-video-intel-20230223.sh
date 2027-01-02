#!/bin/sh
source "../../common/init.sh"

get https://anduin.linuxfromscratch.org/BLFS/${PN}/${P}.tar.xz
acheck

# aautoreconf adds the aclocal dir with xorg-macros.m4 (util-macros)
cd "${S}"
aautoreconf

cd "${T}"

# xvmc/ includes X11/extensions/Xvlib.h without libXv's cflags; xorg-server's
# headers (dixfontstr.h) include X11/fonts/libxfont2.h; intel-virtual-output is
# only built if configure can compile X11/extensions/XShm.h (libXext) with
# X11/Xlibint.h (libX11) and X11/Xproto.h (xorg-proto)
importpkg x11-libs/libXv x11-libs/libXvMC x11-libs/libXfont2 x11-libs/libXext x11-libs/libX11 x11-base/xorg-proto

# xorg-server 1.20's xf86Opt.h has a member named bool, a keyword in C23
export CFLAGS="-O2 -std=gnu17"

doconf --localstatedir=/var --enable-kms-only --enable-uxa

make
make install DESTDIR="${D}"

finalize
