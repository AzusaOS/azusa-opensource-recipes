#!/bin/sh
source "../../common/init.sh"

get https://files.libburnia-project.org/releases/${PN}-${PV/_p/.pl0}.tar.gz
acheck

cd "${T}"

importpkg dev-libs/libburn dev-libs/libisofs

doconf

make
make install DESTDIR="${D}"

finalize
