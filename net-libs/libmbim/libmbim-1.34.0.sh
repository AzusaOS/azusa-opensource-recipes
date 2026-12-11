#!/bin/sh
source "../../common/init.sh"

get https://gitlab.freedesktop.org/mobile-broadband/${PN}/-/archive/${PV}/${P}.tar.bz2
acheck

cd "${T}"

domeson -Dintrospection=false -Dman=false -Dbash_completion=false

finalize
