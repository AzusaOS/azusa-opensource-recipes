#!/bin/sh
source "../../common/init.sh"

get https://sourceforge.net/projects/openipmi/files/OpenIPMI%202.0%20Library/${P}.tar.gz
acheck

cd "${P}"

apatch "${FILESDIR}/openipmi-2.0.26-tinfo.patch"
touch ChangeLog
aautoreconf

importpkg dev-libs/popt ncurses sys-libs/readline dev-libs/openssl dev-libs/glib

cd "${T}"

doconf --with-openssl --with-glib=yes --without-perl --without-python --without-tcl --without-tkinter

make
make install DESTDIR="${D}"

finalize
