#!/bin/sh
source "../../common/init.sh"

get https://dicom.offis.de/download/dcmtk/release/${P}.tar.gz
acheck

cd "${T}"

importpkg zlib media-libs/openjpeg media-libs/libsndfile dev-libs/icu

# shared libraries (BUILD_SHARED_LIBS defaults to OFF): OpenImageIO links dcmtk
# into libOpenImageIO.so, which static non-PIC archives can't go into
docmake -DBUILD_SHARED_LIBS=ON -DDCMTK_WITH_ICU=ON -DDCMTK_WITH_TIFF=ON -DDCMTK_WITH_PNG=ON -DDCMTK_WITH_XML=ON -DDCMTK_WITH_ZLIB=ON -DDCMTK_WITH_OPENSSL=ON -DDCMTK_WITH_DOXYGEN=ON -DDCMTK_WITH_THREADS=ON

finalize
