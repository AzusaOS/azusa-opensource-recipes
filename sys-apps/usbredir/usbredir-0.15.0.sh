#!/bin/sh
source "../../common/init.sh"

get https://gitlab.freedesktop.org/spice/${PN}/-/archive/${P}/${PN}-${P}.tar.bz2
acheck

cd "${T}"

domeson -Dtools=enabled -Dfuzzing=disabled -Dtests=disabled

finalize
