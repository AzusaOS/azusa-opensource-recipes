#!/bin/sh
source "../../common/init.sh"

get https://github.com/${PN}/${PN}/archive/refs/tags/${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

importpkg net-misc/curl

domeson -Ddocs=false -Dtests=false -Dintrospection=false -Dvapi=false \
	-Dconfig-gnome=false -Dconfig-kde=false -Dpacrunner-duktape=false -Drelease=true

finalize
