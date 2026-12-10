#!/bin/sh
source "../../common/init.sh"

# xiph mirror redirects to osuosl, whose CA is not trusted in the sandbox
get https://github.com/xiph/speexdsp/archive/refs/tags/SpeexDSP-${PV}.tar.gz ${P}.tar.gz
acheck

cd "${S}"
aautoreconf

cd "${T}"

doconf --disable-static --disable-examples

make
make install DESTDIR="${D}"

finalize
