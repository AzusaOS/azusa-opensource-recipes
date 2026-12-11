#!/bin/sh
source "../../common/init.sh"

get https://github.com/slembcke/Chipmunk2D/archive/refs/tags/Chipmunk-${PV}.tar.gz "${P}.tar.gz"
acheck

cd "${S}"
# glibc dropped sys/sysctl.h; only used for the BSD/macOS CPU count
sed -i "/sys\/sysctl.h/d" src/cpHastySpace.c

cd "${T}"

docmake -DBUILD_DEMOS=OFF

finalize
