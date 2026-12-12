#!/bin/sh
source "../../common/init.sh"

get https://dlcdn.apache.org//ant/source/apache-${P}-src.tar.xz
acheck

cd "${S}"

export JAVA_HOME="/pkg/main/dev-java.openjdk.core.${OS}.${ARCH}"

./bootstrap.sh
./build.sh -Djavadoc.notrequired=true -Ddist.dir="${D}/pkg/main/${PKG}.core.${PVRF}" dist

finalize
