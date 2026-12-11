#!/bin/sh
source "../../common/init.sh"

get https://github.com/shadow-maint/shadow/releases/download/${PV}/${P}.tar.xz
acheck

cd "${T}"

importpkg app-crypt/libmd dev-libs/libbsd sys-libs/pam sys-libs/acl sys-libs/libxcrypt

# configure & build
doconf --without-group-name-max-length --without-tcb --enable-shared=no --enable-static=yes --with-libpam --with-libcrack --enable-nls --disable-logind

make
make install DESTDIR="${D}"

finalize
