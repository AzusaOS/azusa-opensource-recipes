#!/bin/sh
source "../../common/init.sh"

get https://download.drobilla.net/${P}.tar.xz
acheck

cd "${T}"

importpkg media-libs/lv2 zlib

domeson -Ddocs=disabled -Dtests=disabled

finalize
