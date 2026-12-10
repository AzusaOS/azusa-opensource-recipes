#!/bin/sh
source "../../common/init.sh"

get https://www.openldap.org/software/download/OpenLDAP/openldap-release/${P}.tgz
acheck

cd "${T}"

importpkg sys-libs/db:5.3 openssl dev-libs/cyrus-sasl

doconf

make
make install DESTDIR="${D}"

finalize
