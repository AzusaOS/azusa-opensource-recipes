#!/bin/sh
source "../../common/init.sh"

get https://download.gnome.org/sources/at-spi2-core/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

# includes atk and at-spi2-atk since 2.46
importpkg sys-apps/dbus dev-libs/glib x11-libs/libX11 x11-libs/libXtst x11-libs/libXi dev-libs/libxml2

domeson --sysconfdir=/etc -Duse_systemd=false -Ddocs=false -Dintrospection=enabled

finalize
