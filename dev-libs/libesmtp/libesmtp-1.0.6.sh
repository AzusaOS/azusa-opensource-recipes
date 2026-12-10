#!/bin/sh
source "../../common/init.sh"

get https://github.com/libesmtp/libESMTP/archive/refs/tags/v${PV}.tar.gz ${P}.tar.gz
acheck

importpkg openssl

cd "${S}"

# fix check for openssl
sed 's@SSL_library_init@SSL_new@g' -i configure.ac
aautoreconf

doconf --with-openssl

make
make install DESTDIR="${D}"

finalize
