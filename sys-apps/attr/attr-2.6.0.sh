#!/bin/sh
source "../../common/init.sh"

# the savannah redirector picks dead mirrors: use the master
get https://download-mirror.savannah.gnu.org/releases/attr/${P}.tar.gz
acheck

echo "Compiling ${P} ..."
cd "${T}"

# configure & build
doconf

make
make install DESTDIR="${D}"

cd "${D}"
mv "etc" "pkg/main/${PKG}.core.${PVRF}"

finalize
