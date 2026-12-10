#!/bin/sh
source "../../common/init.sh"

get https://github.com/AOMediaCodec/libavif/archive/v${PV}.tar.gz ${P}.tar.gz
acheck

importpkg X media-video/rav1e media-libs/libaom media-libs/dav1d media-libs/svt-av1 zlib libpng media-libs/libjpeg-turbo dev-libs/glib x11-libs/gdk-pixbuf

cd "${T}"

CMAKEOPTS=(
	-DBUILD_SHARED_LIBS=ON
	-DAVIF_CODEC_AOM=SYSTEM
	-DAVIF_CODEC_DAV1D=SYSTEM
	-DAVIF_CODEC_LIBGAV1=OFF

	# Use system libraries.
	-DAVIF_ZLIBPNG=SYSTEM
	-DAVIF_JPEG=SYSTEM
	-DAVIF_LIBYUV=OFF
	-DAVIF_LIBXML2=OFF
	-DAVIF_BUILD_GDK_PIXBUF=ON

	-DAVIF_ENABLE_WERROR=OFF

	-DAVIF_CODEC_RAV1E=SYSTEM
	-DAVIF_CODEC_SVT=SYSTEM

	-DAVIF_BUILD_EXAMPLES=OFF
	-DAVIF_BUILD_APPS=ON
	-DAVIF_BUILD_TESTS=OFF
	-DAVIF_GTEST=OFF
)

docmake "${CMAKEOPTS[@]}"

finalize
