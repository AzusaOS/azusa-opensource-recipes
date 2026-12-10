#!/bin/sh
source "../../common/init.sh"

get https://download.drobilla.net/${P}.tar.xz
acheck

cd "${T}"

domeson -Ddocs=disabled -Dtests=disabled -Dbenchmarks=disabled

finalize
