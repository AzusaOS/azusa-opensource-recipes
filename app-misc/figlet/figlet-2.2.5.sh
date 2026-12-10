#!/bin/sh
source "../../common/init.sh"

get "$(gentoo_distfile ${P}.tar.gz)"
acheck

cd "${P}"

PREFIX="/pkg/main/${PKG}.core.${PVRF}"
make prefix="$PREFIX" all
make prefix="$PREFIX" DESTDIR="${D}" BINDIR="$PREFIX/bin" MANDIR="/pkg/main/${PKG}.doc.${PVRF}/man" install

finalize
