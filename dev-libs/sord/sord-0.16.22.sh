#!/bin/sh
source "../../common/init.sh"

get https://download.drobilla.net/${P}.tar.xz
acheck

cd "${T}"

importpkg dev-libs/zix dev-libs/serd

domeson -Ddocs=disabled -Dtests=disabled

finalize
