#!/bin/sh
source "../../common/init.sh"
inherit asciidoc

get https://github.com/Yubico/yubikey-personalization/archive/v${PV}.tar.gz ${P}.tar.gz
acheck

importpkg sys-auth/libyubikey

cd "${S}"

# man pages need asciidoc (python)
sed -i "s/^dist_man1_MANS = .*/dist_man1_MANS =/" Makefile.am

aautoreconf

cd "${T}"

# json-c >= 0.14 no longer defines TRUE/FALSE
export CPPFLAGS="${CPPFLAGS} -DTRUE=1 -DFALSE=0"
# ykpers-args.h defines globals in a header
export CFLAGS="-O2 -fcommon"

doconf --disable-static

make
make install DESTDIR="${D}"

finalize
