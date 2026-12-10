#!/bin/sh
source "../../common/init.sh"

get https://dl.matroska.org/downloads/libmatroska/${P}.tar.xz
acheck

cd "${T}"

# -DEbml_DIR=
docmake -DBUILD_SHARED_LIBS=YES -DEBML_DIR=/pkg/main/dev-libs.libebml.core.${OS}.${ARCH}/lib64/cmake/EBML

finalize
