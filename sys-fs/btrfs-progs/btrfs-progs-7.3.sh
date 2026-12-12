#!/bin/sh
source "../../common/init.sh"

get https://www.kernel.org/pub/linux/kernel/people/kdave/${PN}/${PN}-v${PV}.tar.xz
acheck

cd "${S}"

importpkg dev-libs/lzo sys-apps/util-linux zlib libzstd sys-fs/e2fsprogs libudev

export CFLAGS="${CPPFLAGS} -O2"

doconf --disable-documentation --disable-python --disable-convert

make
make install DESTDIR="${D}"

finalize
