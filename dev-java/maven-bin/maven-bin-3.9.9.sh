#!/bin/sh
source "../../common/init.sh"

get https://dlcdn.apache.org/maven/maven-3/${PV}/binaries/apache-maven-${PV}-bin.tar.gz
acheck

cd "${S}"

mkdir -pv "${D}/pkg/main/${PKG}.core.${PVRF}"
mv -v * "${D}/pkg/main/${PKG}.core.${PVRF}"

archive
