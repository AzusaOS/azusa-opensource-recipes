#!/bin/sh
source "../../common/init.sh"

get https://www.aleksey.com/xmlsec/download/${PN}1-${PV}.tar.gz
acheck

cd "${T}"

# libxml2 2.12 made xmlGetLastError() const; old code is built with -Werror
export CFLAGS="${CFLAGS} -O2 -Wno-error -fpermissive"

importpkg sys-devel/libtool dev-libs/libgcrypt dev-libs/libgpg-error dev-libs/nss dev-libs/nspr

doconf --enable-docs --disable-static --with-gcrypt --with-gnutls --with-nspr --with-nss --with-openssl --enable-mans --enable-pkgconfig

make
make install DESTDIR="${D}"

finalize
