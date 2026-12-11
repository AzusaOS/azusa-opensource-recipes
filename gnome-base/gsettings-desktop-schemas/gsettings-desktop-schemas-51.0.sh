#!/bin/sh
source "../../common/init.sh"

get https://download.gnome.org/sources/${PN}/${PV%%.*}/${P}.tar.xz
acheck

cd "${T}"

domeson -Dintrospection=false

finalize
