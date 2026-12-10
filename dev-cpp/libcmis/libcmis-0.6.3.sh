#!/bin/sh
source "../../common/init.sh"

get https://github.com/tdf/${PN}/archive/v${PV}.tar.gz ${P}.tar.gz
acheck

cd "${S}"

aautoreconf

cd "${T}"

importpkg dev-libs/boost

# TODO docbook-to-man required for --with-man
doconf --with-boost="/pkg/main/dev-libs.boost.dev.${OS}.${ARCH}" --program-suffix=-${PV%.*} --disable-werror --without-man --disable-static --enable-client

make -j"$NPROC"
make install DESTDIR="${D}"

finalize
