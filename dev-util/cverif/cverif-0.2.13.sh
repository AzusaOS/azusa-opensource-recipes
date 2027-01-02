#!/bin/sh
source "../../common/init.sh"

# prebuilt binaries: cverif needs rust 1.95, more than our rust. They link glibc
# dynamically, and finalize points them at the Azusa ld.so. apkg-build (0.6.4+)
# only exports the packages of the arch being built, so each arch is its own run
case "${ARCH}" in
	amd64)
		CVERIF_ARCH=x86_64
		;;
	arm64)
		CVERIF_ARCH=aarch64
		;;
	*)
		die "no ${PN} release for ${ARCH}"
		;;
esac

download "https://github.com/KarpelesLab/cverif/releases/download/v${PV}/${PN}-v${PV}-linux-${CVERIF_ARCH}.tar.gz"
# the annotations header for constant-time verification is only in the source
download "https://raw.githubusercontent.com/KarpelesLab/cverif/v${PV}/include/cverif.h"
acheck

# release tarball has no top-level directory, so extract it manually
S="${WORKDIR}/${P}-${CVERIF_ARCH}"
rm -rf "${S}"
mkdir -p "${S}"
tar xf "${WORKDIR}/${PN}-v${PV}-linux-${CVERIF_ARCH}.tar.gz" -C "${S}" || die

cd "${S}"
mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.dev.${PVRF}/include" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
install -m 755 bin/cverif "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
install -m 644 "${WORKDIR}/cverif.h" "${D}/pkg/main/${PKG}.dev.${PVRF}/include/" || die
install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die
cp -r docs "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

finalize
