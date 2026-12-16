#!/bin/sh
source "../../common/init.sh"

get https://download.drobilla.net/${P}.tar.xz
acheck

cd "${T}"

importpkg dev-libs/zix dev-libs/serd dev-libs/sord media-libs/lv2

domeson -Ddocs=disabled -Dtests=disabled

finalize
