#!/bin/sh
source "../../common/init.sh"

get https://github.com/yo8192/fcron/archive/refs/tags/ver${PV//./_}.tar.gz ${P}.tar.gz
acheck

cd "${S}"

sed -i -e '/LIBS/ s/CFLAGS/LDFLAGS/' Makefile.in
aautoreconf

cd "${T}"

importpkg sys-libs/libxcrypt

doconf --disable-checks --without-sendmail --with-boot-install=no --with-systemdsystemunitdir=no --with-editor=/bin/vim --with-username=cron --with-groupname=cron --with-rootname=root --with-rootgroup=root

make
make install DESTDIR="${D}"

finalize
