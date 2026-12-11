#!/bin/sh
source "../../common/init.sh"

get https://github.com/xkbcommon/libxkbcommon/archive/refs/tags/xkbcommon-${PV}.tar.gz ${P}.tar.gz
S="${WORKDIR}/${PN}-xkbcommon-${PV}"
acheck

cd "${T}"

domeson

finalize
