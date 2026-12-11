#!/bin/sh
source "../../common/init.sh"

get https://github.com/dogecoin/dogecoin/releases/download/v${PV}/dogecoin-${PV}.tar.gz
acheck

cd "${S}"

# boost >= 1.89 has no boost_system library (header-only)
sed -i -e "/^AX_BOOST_SYSTEM/d" -e "s/\$BOOST_SYSTEM_LIB//g" configure.ac
grep -rl BOOST_SYSTEM_LIB src --include=Makefile*.am | xargs -r sed -i "s/\$(BOOST_SYSTEM_LIB)//g" || true
aautoreconf

cd "${T}"

importpkg dev-libs/boost dev-libs/libevent sys-libs/db:5.3

CXXFLAGS="-O2 -std=gnu++17" doconf --with-boost-libdir="/pkg/main/dev-libs.boost.libs.${OS}.${ARCH}/lib$LIB_SUFFIX" --enable-asm --without-qtdbus --without-qrencode --enable-wallet --with-daemon --disable-bench --without-libs --without-gui --without-rapidcheck --disable-fuzz --disable-ccache --disable-static --with-system-libsecp256k1 --with-system-univalue
#--with-miniupnpc --enable-upnp-default --enable-zmq --disable-util-cli --disable-util-tx --disable-util-wallet

make -j"$NPROC"
make install DESTDIR="${D}"

finalize
