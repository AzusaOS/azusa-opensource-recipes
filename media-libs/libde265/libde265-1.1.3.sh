#!/bin/sh
source "../../common/init.sh"

get https://github.com/strukturag/libde265/releases/download/v${PV}/${P}.tar.gz
acheck

cd "${T}"

docmake -DENABLE_DECODER=ON -DENABLE_ENCODER=OFF -DENABLE_SDL=OFF

finalize
