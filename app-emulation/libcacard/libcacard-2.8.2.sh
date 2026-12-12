#!/bin/sh
source "../../common/init.sh"

get https://www.spice-space.org/download/libcacard/${P}.tar.xz
acheck

importpkg sys-apps/pcsc-lite dev-libs/nss dev-libs/nspr

cd "${T}"

domeson -Dpcsc=enabled -Ddisable_tests=true

finalize
