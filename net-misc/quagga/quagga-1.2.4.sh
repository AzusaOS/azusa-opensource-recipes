#!/bin/sh
source "../../common/init.sh"

get https://download.savannah.gnu.org/releases/quagga/${P}.tar.gz
acheck

# small fix
sed -i 's/__packed/__attribute__((__packed__))/' "$S/lib/prefix.h"

cd "${T}"

importpkg ncurses sys-libs/readline sys-libs/libxcrypt
#export CC="gcc $CPPFLAGS"
export CPPFLAGS="${CPPFLAGS} -fcommon"
export LIBS="-lcrypt"
export CFLAGS="-O2 -std=gnu17"

# configure & build
doconf

make
make install DESTDIR="${D}"

finalize
