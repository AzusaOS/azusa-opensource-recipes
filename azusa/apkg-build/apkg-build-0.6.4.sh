#!/bin/sh
source "../../common/init.sh"

# prebuilt static binaries. apkg-build (0.6.4+) only exports the packages of
# the arch being built, so each arch is its own run
case "${ARCH}" in
	amd64)
		APKG_ARCH=x86_64
		;;
	arm64)
		APKG_ARCH=aarch64
		;;
	386)
		APKG_ARCH=i686
		;;
	arm)
		APKG_ARCH=armv7
		;;
	*)
		die "no ${PN} release for ${ARCH}"
		;;
esac

download "https://github.com/AzusaOS/apkg-build/releases/download/v${PV}/${PN}-v${PV}-linux-${APKG_ARCH}.tar.gz"

# release tarball has no top-level directory, so extract it manually
S="${WORKDIR}/${P}-${APKG_ARCH}"
rm -rf "${S}"
mkdir -p "${S}"
tar xf "${WORKDIR}/${PN}-v${PV}-linux-${APKG_ARCH}.tar.gz" -C "${S}" || die

cd "${S}"

mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
install -m 755 apkg-build "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

finalize
