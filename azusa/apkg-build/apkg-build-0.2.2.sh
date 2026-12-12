#!/bin/sh
source "../../common/init.sh"

# prebuilt static binaries: package every arch the release provides in a single run
APKG_ARCHES="aarch64 armv7 i686 x86_64"

for APKG_ARCH in $APKG_ARCHES; do
	download "https://github.com/AzusaOS/apkg-build/releases/download/v${PV}/${PN}-v${PV}-linux-${APKG_ARCH}.tar.gz"
done

for APKG_ARCH in $APKG_ARCHES; do
	case $APKG_ARCH in
		x86_64)
			ARCH=amd64
			;;
		aarch64)
			ARCH=arm64
			;;
		i686)
			ARCH=386
			;;
		armv7)
			ARCH=arm
			;;
	esac
	# release tarball has no top-level directory, so extract it manually
	S="${WORKDIR}/${P}-${APKG_ARCH}"
	rm -rf "${S}" "${D}"
	mkdir -p "${S}"
	tar xf "${WORKDIR}/${PN}-v${PV}-linux-${APKG_ARCH}.tar.gz" -C "${S}" || die

	cd "${S}"

	PVRF="${PV}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	install -m 755 apkg-build "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

	finalize
done
