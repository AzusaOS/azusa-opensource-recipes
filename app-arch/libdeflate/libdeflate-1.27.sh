#!/bin/sh
source "../../common/init.sh"

get https://github.com/ebiggers/libdeflate/archive/refs/tags/v${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

docmake -DLIBDEFLATE_BUILD_STATIC_LIB=ON -DLIBDEFLATE_BUILD_TESTS=OFF

finalize
