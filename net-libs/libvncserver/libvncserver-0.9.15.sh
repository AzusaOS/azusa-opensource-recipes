#!/bin/sh
source "../../common/init.sh"

MY_P="LibVNCServer-${PV}"

get https://github.com/LibVNC/${PN}/archive/${MY_P}.tar.gz
acheck

cd "${T}"

importpkg dev-libs/openssl

export CFLAGS="${CPPFLAGS} -O2"

docmake -DWITH_GCRYPT=ON -DWITH_OPENSSL=ON

finalize
