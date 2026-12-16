#!/bin/sh
source "../../common/init.sh"

get https://download.gnome.org/sources/${PN}/${PV%.*}/${P}.tar.xz
acheck

cd "${T}"

importpkg gnome-base/gsettings-desktop-schemas

domeson -Dlibproxy=disabled

finalize
