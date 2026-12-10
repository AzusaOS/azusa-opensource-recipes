#!/bin/sh
source "../../common/init.sh"

get https://github.com/ImageMagick/ImageMagick6/archive/refs/tags/${PV}.tar.gz ImageMagick-${PV}.tar.gz
acheck

cd "${T}"

importpkg X sys-devel/libtool app-arch/bzip2 sys-apps/util-linux dev-libs/libbsd media-libs/libjpeg-turbo sci-libs/fftw media-libs/tiff app-arch/zstd

doconf --sysconfdir=/etc --enable-hdri --with-modules --disable-static --with-fftw=yes --with-jxl=yes

make
make install DESTDIR="${D}"

finalize
