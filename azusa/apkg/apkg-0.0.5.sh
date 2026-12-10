#!/bin/sh
source "../../common/init.sh"

# prebuilt static binaries: package every supported arch in a single run
APKG_ARCHES="x86_64 aarch64"

# fetch everything first, acheck disables networking
for APKG_ARCH in $APKG_ARCHES; do
	download "https://github.com/AzusaOS/apkgrs/releases/download/v${PV}/${PN}-v${PV}-linux-${APKG_ARCH}.tar.gz"
done
acheck

for APKG_ARCH in $APKG_ARCHES; do
	case $APKG_ARCH in
		x86_64)
			ARCH=amd64
			;;
		aarch64)
			ARCH=arm64
			;;
	esac
	PVRF="${PVR}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	# release tarball has no top-level directory, so extract it manually
	S="${WORKDIR}/${P}-${APKG_ARCH}"
	rm -rf "${S}" "${D}"
	mkdir -p "${S}"
	tar xf "${WORKDIR}/${PN}-v${PV}-linux-${APKG_ARCH}.tar.gz" -C "${S}" || die

	cd "${S}"
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	install -m 755 apkg apkg-convert apkg-index "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

	finalize
done
