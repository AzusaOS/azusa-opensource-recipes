#!/bin/sh
source "../../common/init.sh"

get https://download.sourceforge.net/wvware/${P}.tar.bz2
acheck

cd "${S}"

# .la generation relies on the LOCATION target property, removed in cmake 4
sed -i '/CREATE_LIBTOOL_FILE/d' src/CMakeLists.txt

cd "${T}"

importpkg sys-libs/glibc sys-libs/zlib libxml-2.0

docmake -DCMAKE_POLICY_VERSION_MINIMUM=3.5

finalize
