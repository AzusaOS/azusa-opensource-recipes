#!/bin/sh
source "../../common/init.sh"

get https://download.savannah.gnu.org/releases/lzip/${P}.tar.gz
acheck

cd "${T}"

doconf

make
make install DESTDIR="${D}"

finalize
