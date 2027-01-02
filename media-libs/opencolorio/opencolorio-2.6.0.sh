#!/bin/sh
source "../../common/init.sh"

get https://github.com/AcademySoftwareFoundation/OpenColorIO/archive/refs/tags/v${PV}.tar.gz "${P}.tar.gz"
acheck

cd "${T}"

# since 2.2 the apps use OpenEXR, not OpenImageIO (which needs this package);
# ociobakelut needs lcms2
importpkg dev-libs/imath dev-cpp/pystring dev-libs/expat dev-cpp/yaml-cpp sys-libs/minizip-ng zlib media-libs/openexr media-libs/lcms

CMAKEOPTS=(
	-DBUILD_SHARED_LIBS=ON
	-DOCIO_BUILD_DOCS=OFF # xxx fixme
	-DOCIO_BUILD_PYTHON=ON
	-DOCIO_BUILD_JAVA=OFF
	-DOCIO_BUILD_APPS=ON
	-DOCIO_BUILD_TESTS=OFF
	-DOCIO_BUILD_GPU_TESTS=OFF
	-DOCIO_BUILD_FROZEN_DOCS=OFF # xxx fixme
	-DOCIO_INSTALL_EXT_PACKAGES=NONE
	# its Findpystring only looks for pystring.h right under the include dirs, or
	# under include/pystring of pystring_ROOT
	-Dpystring_ROOT=/pkg/main/dev-cpp.pystring.dev.${OS}.${ARCH}
)

docmake "${CMAKEOPTS[@]}"

finalize
