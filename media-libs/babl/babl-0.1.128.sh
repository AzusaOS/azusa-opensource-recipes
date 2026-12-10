#!/bin/sh
source "../../common/init.sh"

get https://download.gimp.org/pub/babl/0.1/${P}.tar.xz
acheck

cd "${T}"

importpkg lcms2

# old vapigen chokes on current gir doc:format; docs need python typogrify
domeson -Denable-vapi=false -Dwith-docs=false -Dgi-docgen=disabled

ninja
DESTDIR="${D}" ninja install

finalize
