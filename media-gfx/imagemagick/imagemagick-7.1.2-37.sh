#!/bin/sh
source "../../common/init.sh"

get https://github.com/ImageMagick/ImageMagick/archive/refs/tags/${PV}.tar.gz ImageMagick-${PV}.tar.gz
acheck

cd "${T}"

importpkg X sys-devel/libtool app-arch/bzip2 sys-apps/util-linux dev-libs/libbsd media-libs/libjpeg-turbo sci-libs/fftw media-libs/libjxl app-arch/zstd sys-libs/libxcrypt

doconf --sysconfdir=/etc --enable-hdri --with-modules --with-perl --disable-static --with-fftw=yes

make
make install DESTDIR="${D}"

KEEP_LA_FILES=1
find "${D}" -name '*.la' -exec sed -i -e "/^dependency_libs/s:=.*:='':" {} +

finalize
