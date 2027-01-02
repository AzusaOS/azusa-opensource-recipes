#!/bin/sh
source "../../common/init.sh"

get https://github.com/TigerVNC/${PN}/archive/v${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

# gnutls/nettle: protocol encryption and the RSA-AES security types
importpkg X media-libs/fontconfig zlib libjpeg sys-libs/pam pixman-1 net-libs/gnutls dev-libs/nettle

# tigervnc only accepts FLTK 1.3 (CMakeLists errors on FL_MINOR_VERSION != 3)
# and the current fltk is 1.4, so point FindFLTK at the 1.3.5 packages
FLTK13="/pkg/main/x11-libs.fltk.dev.1.3.5.${OS}.${ARCH}"
FLTK13LIB="${FLTK13}/lib${LIB_SUFFIX}"

docmake -DGETTEXT_INCLUDE_DIR=/pkg/main/sys-libs.glibc.dev.${OS}.${ARCH}/include -DFLTK_MATH_LIBRARY= \
	-DFLTK_INCLUDE_DIR="${FLTK13}/include" -DFLTK_BASE_LIBRARY_RELEASE="${FLTK13LIB}/libfltk.so" \
	-DFLTK_GL_LIBRARY_RELEASE="${FLTK13LIB}/libfltk_gl.so" -DFLTK_FORMS_LIBRARY_RELEASE="${FLTK13LIB}/libfltk_forms.so" \
	-DFLTK_IMAGES_LIBRARY_RELEASE="${FLTK13LIB}/libfltk_images.so" \
	-DFLTK_FLUID_EXECUTABLE="/pkg/main/x11-libs.fltk.core.1.3.5.${OS}.${ARCH}/bin/fluid" \
	-DENABLE_SELINUX=OFF -DENABLE_SYSTEMD=OFF -DINSTALL_SYSTEMD_UNITS=OFF

finalize
