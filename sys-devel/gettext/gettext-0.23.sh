#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnu.org/pub/gnu/${PN}/${P}.tar.gz
acheck

cd "${T}"

# a C# compiler in the build root gets picked up, without the sources it needs
doconf --disable-csharp

make
make install DESTDIR="${D}"

finalize
