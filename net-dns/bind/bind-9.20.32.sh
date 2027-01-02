#!/bin/sh
source "../../common/init.sh"

get https://downloads.isc.org/isc/bind9/${PV}/${P}.tar.xz
acheck

cd "${T}"

importpkg zlib sys-libs/libcap sys-libs/ncurses sys-libs/readline dev-libs/libuv dev-libs/userspace-rcu net-libs/nghttp2 dev-libs/jemalloc

CONFIGURE=(
	--sysconfdir=/etc
	--localstatedir=/var
	--with-openssl=/pkg/main/dev-libs.openssl.dev.${OS}.${ARCH}
	--with-lmdb=/pkg/main/dev-db.lmdb.dev.${OS}.${ARCH}
	--with-libxml2
	--with-json-c
	--with-zlib
	--with-readline="readline"
	--with-libidn2=/pkg/main/net-dns.libidn2.dev.${OS}.${ARCH}
)

# bind seems to ignore CPPFLAGS
export CFLAGS="${CPPFLAGS} -O2"

# doc/misc/cfg_test links libisccfg, which needs libns: ld doesn't look in -L
# dirs for DT_NEEDED entries, so point it at the uninstalled libs
for l in isc dns ns isccfg isccc; do
	export LDFLAGS="${LDFLAGS} -Wl,-rpath-link,${T}/lib/${l}/.libs"
done

# the release tarball ships prebuilt man pages; the build root's sphinx-build
# (Sphinx 4 on python 3.9, mismatched docutils) crashes, so don't use it
export ac_cv_path_SPHINX_BUILD=
# configure only installs them if doc/man/named.conf.5in exists relative to
# the build dir (it checks the wrong dir when building out of tree)
mkdir -p doc/man
cp "${S}/doc/man/named.conf.5in" doc/man/ || die

doconf "${CONFIGURE[@]}"

make
make install DESTDIR="${D}"

finalize
