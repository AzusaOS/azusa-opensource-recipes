#!/bin/sh
source "../../common/init.sh"

get https://www.x.org/pub/individual/data/${PN}/${P}.tar.bz2
acheck

cd "${T}"

domeson -Dxorg-rules-symlinks=true

finalize
