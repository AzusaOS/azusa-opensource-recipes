#!/bin/sh
source "../../common/init.sh"

get "$(gentoo_distfile ${P}.tar.bz2)"
acheck

cd "${S}"

apatch "$FILESDIR/${PN}-1.2.0.13-export-symbols.patch"

doconf --disable-static LIBS="-lstdc++ -lm"

make
make install DESTDIR="${D}"

finalize
