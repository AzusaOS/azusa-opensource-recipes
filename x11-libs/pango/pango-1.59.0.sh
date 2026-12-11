#!/bin/sh
source "../../common/init.sh"

get https://download.gnome.org/sources/${PN}/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

importpkg dev-libs/glib dev-libs/fribidi media-libs/harfbuzz media-libs/fontconfig media-libs/freetype x11-libs/cairo

domeson --wrap-mode=nofallback -Dintrospection=disabled -Ddocumentation=false -Dbuild-testsuite=false -Dbuild-examples=false

finalize
