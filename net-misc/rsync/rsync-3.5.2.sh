#!/bin/sh
source "../../common/init.sh"

get https://download.samba.org/pub/rsync/${P}.tar.gz
acheck

importpkg openssl libzstd liblz4 libxxhash net-dns/libidn2

cd "${T}"

doconf

make
make install DESTDIR="${D}"

finalize
