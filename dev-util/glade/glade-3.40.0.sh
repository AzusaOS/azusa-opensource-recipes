#!/bin/sh
source "../../common/init.sh"

get https://download.gnome.org/sources/${PN}/${PV%.*}/${P}.tar.xz
acheck

cd "${S}"

# help needs itstool, which needs the python libxml2 bindings
sed -i "/^subdir('help')$/d; /^subdir('tests')$/d" meson.build

cd "${T}"

importpkg zlib x11-libs/gtk+ dev-libs/libxml2

domeson -Dgjs=disabled -Dpython=disabled -Dgtk_doc=false -Dintrospection=false -Dman=false

finalize
