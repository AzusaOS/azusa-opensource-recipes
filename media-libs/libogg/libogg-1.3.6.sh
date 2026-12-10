#!/bin/sh
source "../../common/init.sh"

get https://github.com/xiph/ogg/releases/download/v${PV}/${P}.tar.gz
acheck

cd "${T}"

doconf

make
make install DESTDIR="${D}"

finalize
