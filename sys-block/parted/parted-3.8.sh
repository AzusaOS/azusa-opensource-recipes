#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnu.org/gnu/${PN}/${P}.tar.xz
acheck

cd "${S}"


cd "${T}"

importpkg sys-apps/util-linux sys-fs/lvm2 sys-libs/readline sys-libs/ncurses

export CFLAGS="-O2 -std=gnu17"
doconf

# fix calls to major() and minor()
echo "#include <sys/sysmacros.h>" >>lib/config.h

make
make install DESTDIR="${D}"

finalize
