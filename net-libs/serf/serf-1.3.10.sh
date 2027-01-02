#!/bin/sh
source "../../common/init.sh"

get https://archive.apache.org/dist/serf/${P}.tar.bz2
acheck

cd "${P}"

sed -i "/Append/s:RPATH=libdir,::"          SConstruct
sed -i "/Default/s:lib_static,::"           SConstruct
sed -i "/Alias/s:install_static,::"         SConstruct

importpkg zlib openssl expat uuid

# by the package path: /usr/bin/scons can still be an scons for an older python
SCONS="/pkg/main/dev-util.scons.mod.${OS}.${ARCH}/bin/scons"
# apr 1.7.6's apr-1-config only prints sane paths when run by its versioned
# path (see dev-libs/apr), so resolve the package links
APR="$(readlink -f /pkg/main/dev-libs.apr.core.${OS}.${ARCH})/bin/apr-1-config"
APU="$(readlink -f /pkg/main/dev-libs.apr-util.core.${OS}.${ARCH})/bin/apu-1-config"
"$SCONS" PREFIX="/pkg/main/${PKG}.core.${PVRF}" APR="$APR" APU="$APU" CPPFLAGS="$CPPFLAGS" LINKFLAGS="$LDFLAGS"
"$SCONS" PREFIX="${D}/pkg/main/${PKG}.core.${PVRF}" install

finalize
