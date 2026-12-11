#!/bin/sh
source "../../common/init.sh"

get https://github.com/shlomif/fortune-mod/archive/refs/tags/${P}.tar.gz ${P}.tar.gz
S="${WORKDIR}/${PN}-${P}/${PN}"
acheck

importpkg app-text/recode

cd "${S}"

domake() {
	make \
		prefix="$1/pkg/main/${PKG}.core.${PVRF}" \
		FORTDIR="$1/pkg/main/${PKG}.core.${PVRF}/bin" \
		COOKIEDIR="$1/pkg/main/${PKG}.data.${PVRF}" \
		LOCALDIR="$1/usr/share/games/fortunes" \
		BINDIR="$1/pkg/main/${PKG}.core.${PVRF}/bin" \
		BINMANDIR="$1/pkg/main/${PKG}.doc.${PVRF}/man/man1" \
		FORTMANDIR="$1/pkg/main/${PKG}.doc.${PVRF}/man/man6" \
		LDFLAGS="$LDFLAGS" \
		CC="gcc -std=gnu17 -fpermissive" \
		$2
}

domake
domake "$D" install

finalize
