#!/bin/sh
source "../../common/init.sh"

get https://github.com/libical/libical/releases/download/v${PV}/${P}.tar.gz
acheck

cd "${T}"

importpkg dev-libs/libxml2 dev-libs/icu
# vapi off: old vapigen chokes on current gir doc:format
# icalrecur.c uses FALSE, which ICU only defines on request since ICU 68
export CPPFLAGS="${CPPFLAGS} -DU_DEFINE_FALSE_AND_TRUE=1"
export CFLAGS="$CPPFLAGS"

cmake "${CHPATH}/${P}" -DCMAKE_INSTALL_PREFIX=/pkg/main/${PKG}.core.${PVRF} -DCMAKE_BUILD_TYPE=Release \
	-DSHARED_ONLY=yes -DICAL_BUILD_DOCS=false -DLIBICAL_BUILD_TESTING=false -DGOBJECT_INTROSPECTION=true -DICAL_GLIB_VAPI=false

make
make install DESTDIR="${D}"

finalize
