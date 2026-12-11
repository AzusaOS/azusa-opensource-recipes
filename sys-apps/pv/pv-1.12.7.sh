#!/bin/sh
source "../../common/init.sh"

get https://www.ivarch.com/programs/sources/${P}.tar.gz
acheck

cd "${T}"

doconf

make
make install DESTDIR="${D}"

finalize
