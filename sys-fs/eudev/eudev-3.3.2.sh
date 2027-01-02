#!/bin/sh
source "../../common/init.sh"

get https://github.com/eudev-project/eudev/releases/download/v${PV}/${P}.tar.gz
acheck

cd "${T}"

importpkg sys-apps/util-linux

# libselinux is found through pkg-config but not imported; Azusa has no SELinux
doconf --disable-selinux --enable-manpages --disable-static --config-cache --enable-hwdb --with-rootlibexecdir=/lib$LIB_SUFFIX/udev

make
make install DESTDIR="${D}"

finalize
