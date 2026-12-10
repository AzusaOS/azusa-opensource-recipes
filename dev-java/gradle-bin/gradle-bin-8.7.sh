#!/bin/sh
source "../../common/init.sh"

MY_PN=${PN%%-bin}
MY_P="${MY_PN}-${PV/_rc/-rc-}"

get https://services.gradle.org/distributions/${MY_P}-all.zip "${P}.zip"
acheck

cd "${S}"

mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/"

mv -v bin "${D}/pkg/main/${PKG}.core.${PVRF}/"
mv -v lib "${D}/pkg/main/${PKG}.core.${PVRF}/"

finalize
