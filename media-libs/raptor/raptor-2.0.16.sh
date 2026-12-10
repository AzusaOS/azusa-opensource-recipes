#!/bin/sh
source "../../common/init.sh"

MY_PN=${PN}2
MY_P=${MY_PN}-${PV}

get https://download.librdf.org/source/${MY_P}.tar.gz
acheck

# xmlEntity.checked was removed in libxml2 2.11
sed -i 's/^#if LIBXML_VERSION >= 20627$/#if LIBXML_VERSION >= 20627 \&\& LIBXML_VERSION < 21100/' "${S}"/src/raptor_libxml.c

cd "${T}"

# old K&R-isms trip C23 (gcc 15 default)
export CFLAGS="${CFLAGS} -std=gnu17"

doconf --with-www=curl --with-html-dir="/pkg/main/${PKG}.doc.${PVRF}/html" --with-yajl --disable-static --with-icu-config=/bin/icu-config

make
make install DESTDIR="${D}"

finalize
