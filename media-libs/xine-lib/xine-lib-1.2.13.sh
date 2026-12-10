#!/bin/sh
source "../../common/init.sh"

get https://downloads.sourceforge.net/xine/${P}.tar.xz
acheck

cd "${P}"

sed -e 's|wand/magick_wand.h|MagickWand/MagickWand.h|' \
    -i src/video_dec/image.c

sed -e 's/\(xcb-shape >= 1.0\)/xcb \1/' \
    -i m4/video_out.m4

cd "${T}"

# xine-lib 1.2.13 still uses the pre-ffmpeg-7 channel layout API
importpkg zlib ncurses x11 xext xv sys-libs/gpm x11-libs/libXinerama media-libs/libaom net-libs/libssh2 media-video/ffmpeg:6.1

# gcc 14+ made pointer/int mismatches errors
export CFLAGS="${CFLAGS} -O2 -fpermissive"

doconf --disable-vcd --with-external-dvdnav

make
make install DESTDIR="${D}"

finalize
