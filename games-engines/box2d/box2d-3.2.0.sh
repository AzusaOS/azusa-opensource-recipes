#!/bin/sh
source "../../common/init.sh"

get https://github.com/erincatto/box2d/archive/refs/tags/v${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

docmake -DBUILD_SHARED_LIBS=ON -DBOX2D_SAMPLES=OFF -DBOX2D_BENCHMARKS=OFF -DBOX2D_DOCS=OFF -DBOX2D_UNIT_TESTS=OFF

finalize
