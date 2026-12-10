#!/bin/sh
source "../../common/init.sh"

get https://github.com/leethomason/tinyxml2/archive/${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

docmake -DBUILD_SHARED_LIBS=ON -Dtinyxml2_BUILD_TESTING=OFF

finalize
