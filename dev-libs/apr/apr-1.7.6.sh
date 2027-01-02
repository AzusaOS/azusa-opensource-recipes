#!/bin/sh
source "../../common/init.sh"

get https://archive.apache.org/dist/${PN}/${P}.tar.bz2
acheck

cd "${T}"

# configure probes are not valid C23 (gcc 15 default)
export CFLAGS="${CFLAGS} -std=gnu17"

doconf

make
make install DESTDIR="${D}"

# configure leaves APR_CROSS_COMPILING empty when --host and --build are both
# given and equal, so apr-1-config thinks it is cross compiling whenever it
# isn't run by its versioned path, and prefixes every path with its own
cfg="${D}/pkg/main/${PKG}.core.${PVRF}/bin/apr-1-config"
sed -i 's/^cross_compiling=$/cross_compiling=no/' "$cfg" || die
grep -q '^cross_compiling=no$' "$cfg" || die "apr-1-config: cross_compiling not fixed"

finalize
