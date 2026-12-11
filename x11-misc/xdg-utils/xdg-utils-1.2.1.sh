#!/bin/sh
source "../../common/init.sh"

get https://gitlab.freedesktop.org/xdg/xdg-utils/-/archive/v${PV}/${PN}-v${PV}.tar.gz ${P}.tar.gz
S="${WORKDIR}/${PN}-v${PV}"
acheck

cd "${S}"

doconf

make
make install DESTDIR="${D}"

finalize
