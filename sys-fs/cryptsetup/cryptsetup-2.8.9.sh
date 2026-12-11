#!/bin/sh
source "../../common/init.sh"

get https://www.kernel.org/pub/linux/utils/cryptsetup/v${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

importpkg sys-apps/util-linux sys-fs/lvm2 dev-libs/popt dev-libs/json-c

doconf --disable-asciidoc --disable-ssh-token

make
make install DESTDIR="${D}"

finalize
