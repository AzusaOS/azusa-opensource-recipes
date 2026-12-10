#!/bin/sh
source "../../common/init.sh"

get https://github.com/qpdf/qpdf/releases/download/release-${P}/${P}.tar.gz
acheck

cd "${P}"

importpkg media-libs/libjpeg-turbo sys-libs/zlib

doconf --disable-static

make
make install DESTDIR="${D}"

finalize
