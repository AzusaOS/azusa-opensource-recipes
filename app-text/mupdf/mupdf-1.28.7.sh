#!/bin/sh
source "../../common/init.sh"

get https://mupdf.com/downloads/archive/${P}-source.tar.gz
acheck

cd "${S}"

importpkg zlib media-libs/freetype media-libs/harfbuzz media-libs/jbig2dec media-libs/libjpeg-turbo media-libs/openjpeg dev-lang/mujs x11-libs/libX11 x11-libs/libXext

MAKEOPTS=(
	USE_SYSTEM_LIBS=yes
	USE_SYSTEM_LCMS2=no
	USE_SYSTEM_GUMBO=no
	USE_SYSTEM_EXTRACT=no
	USE_SYSTEM_GLUT=no
	HAVE_GLUT=no
	HAVE_X11=yes
	tesseract=no
	barcode=no
	shared=yes
	verbose=yes
	DESTDIR="${D}"
	prefix="/pkg/main/${PKG}.core.${PVRF}"
	libdir="/pkg/main/${PKG}.core.${PVRF}/lib$LIB_SUFFIX"
	build=release
	docdir="/pkg/main/${PKG}.doc.${PVRF}"
)

make "${MAKEOPTS[@]}"
make install "${MAKEOPTS[@]}"

ln -sfv mupdf-x11 "${D}/pkg/main/${PKG}.core.${PVRF}/bin/mupdf"

finalize
