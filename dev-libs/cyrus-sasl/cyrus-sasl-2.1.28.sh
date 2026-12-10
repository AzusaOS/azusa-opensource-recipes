#!/bin/sh
source "../../common/init.sh"

get https://github.com/cyrusimap/cyrus-sasl/releases/download/${P}/${P}.tar.gz
acheck

cd "${T}"

# md5.c uses pre-ANSI prototypes, invalid in C23 (gcc 15 default)
export CFLAGS="${CFLAGS} -std=gnu17 -fpermissive"

importpkg zlib libcrypt

doconf --with-dblib=gdbm --with-gdbm=/pkg/main/sys-libs.gdbm.dev.${OS}.${ARCH} --with-openssl=/pkg/main/dev-libs.openssl.dev.${OS}.${ARCH} --with-pam=/pkg/main/sys-libs.pam.dev.${OS}.${ARCH} --with-mysql=/pkg/main/dev-db.mariadb.dev.${OS}.${ARCH} --with-pgsql=/pkg/main/dev-db.postgresql.dev.${OS}.${ARCH} --with-sqlite3=/pkg/main/dev-db.sqlite.dev.${OS}.${ARCH}

make
make install DESTDIR="${D}"

finalize
