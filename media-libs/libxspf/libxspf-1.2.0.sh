#!/bin/sh
source "../../common/init.sh"

get https://downloads.xiph.org/releases/xspf/${P}.tar.bz2
acheck

cd "${S}"

apatch "${FILESDIR}/${P}"-*.patch

# bundled 2012 libtool breaks with current bash; automake dropped dist-lzma
sed -i 's/dist-lzma//' Makefile.am configure.ac
aautoreconf

cd "${T}"

importpkg expat dev-libs/uriparser

doconf

make
make install DESTDIR="${D}"

finalize
