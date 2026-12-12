#!/bin/sh
source "../../common/init.sh"

get https://downloads.sourceforge.net/aa-project/${P}.tar.gz
acheck

apatch "$FILESDIR/aalib-1.4_rc4-m4.patch"

# ncurses WINDOW is opaque
sed -i -e "s/stdscr->_maxx + 1/getmaxx(stdscr)/" -e "s/stdscr->_maxy + 1/getmaxy(stdscr)/" "${S}/src/aacurses.c"

cd "${T}"

# ancient configure tests use implicit int, rejected by gcc 14+ in C99 and later
export CFLAGS="${CFLAGS} -std=gnu89"
# libncurses needs libtinfo (split build)
export LIBS="-L/pkg/main/sys-libs.ncurses.dev.${OS}.${ARCH}/lib -ltinfo"

doconflight --disable-static --with-ncurses=/pkg/main/sys-libs.ncurses.dev.${OS}.${ARCH} --with-gpm-mouse=/pkg/main/sys-libs.gpm.dev.${OS}.${ARCH}

make
make install DESTDIR="${D}"

finalize
