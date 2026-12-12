#!/bin/sh
source "../../common/init.sh"

MY_P=DevIL-${PV}
get https://download.sourceforge.net/openil/${MY_P}.tar.gz
acheck

importpkg zlib media-libs/libpng media-libs/libjpeg-turbo media-libs/tiff media-libs/lcms2 media-libs/jasper media-libs/openexr

cd "${T}"

CMAKE_ROOT="${WORKDIR}/DevIL/DevIL" docmake -DCMAKE_POLICY_VERSION_MINIMUM=3.5

finalize
