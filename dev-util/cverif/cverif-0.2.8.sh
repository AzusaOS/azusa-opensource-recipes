#!/bin/sh
source "../../common/init.sh"

# prebuilt binaries: cverif needs rust 1.95, more than our rust. They link glibc
# dynamically: package every arch the release provides in a single run, and
# point each at its arch's Azusa ld.so
CVERIF_ARCHES="x86_64 aarch64"

# fetch everything first, acheck disables networking
for CVERIF_ARCH in $CVERIF_ARCHES; do
	download "https://github.com/KarpelesLab/cverif/releases/download/v${PV}/${PN}-v${PV}-linux-${CVERIF_ARCH}.tar.gz"
done
# the annotations header for constant-time verification is only in the source
download "https://raw.githubusercontent.com/KarpelesLab/cverif/v${PV}/include/cverif.h"
acheck

# fixelf runs this machine's patchelf, whatever the arch being packaged
BUILD_ARCH="${ARCH}"

for CVERIF_ARCH in $CVERIF_ARCHES; do
	case $CVERIF_ARCH in
		x86_64)
			ARCH=amd64
			;;
		aarch64)
			ARCH=arm64
			;;
	esac
	PVRF="${PVR}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	S="${WORKDIR}/${P}-${CVERIF_ARCH}"
	rm -rf "${S}" "${D}"
	mkdir -p "${S}"
	tar xf "${WORKDIR}/${PN}-v${PV}-linux-${CVERIF_ARCH}.tar.gz" -C "${S}" || die

	cd "${S}"
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.dev.${PVRF}/include" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	install -m 755 bin/cverif "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 "${WORKDIR}/cverif.h" "${D}/pkg/main/${PKG}.dev.${PVRF}/include/" || die
	install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die
	cp -r docs "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

	# finalize, but fixelf with this machine's patchelf
	ARCH="${BUILD_ARCH}" fixelf
	organize
	archive
done
