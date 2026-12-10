#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnome.org/pub/gnome/sources/rest/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

export XDG_DATA_DIRS="/usr/share:/pkg/main/dev-libs.gobject-introspection.core.${OS}.${ARCH}/share:/pkg/main/net-libs.libsoup.core.${OS}.${ARCH}/share"

domeson

finalize
