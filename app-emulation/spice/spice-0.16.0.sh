#!/bin/sh
source "../../common/init.sh"

get https://www.spice-space.org/download/releases/spice-server/${P}.tar.bz2
acheck

cd "${T}"

importpkg libjpeg zlib openssl libsasl2 app-emulation/spice-protocol app-emulation/libcacard app-arch/lz4 media-libs/opus x11-libs/pixman media-libs/gstreamer media-libs/gst-plugins-base libudev

# meson build script is broken and looks for ./doxygen.sh which is not included in the source
doconf --enable-lz4 --with-sasl --enable-smartcard --enable-gstreamer=1.0 --disable-manual --disable-tests

make
make install DESTDIR="${D}"

finalize
