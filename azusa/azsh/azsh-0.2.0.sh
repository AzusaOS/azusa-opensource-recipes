#!/bin/sh
source "../../common/init.sh"

# prebuilt static binaries (fullrust, no libc): package every supported arch in a single run
AZSH_ARCHES="x86_64 aarch64 i686 armv7"

# fetch everything first, acheck disables networking
for AZSH_ARCH in $AZSH_ARCHES; do
	download "https://github.com/AzusaOS/azsh/releases/download/v${PV}/${PN}-v${PV}-linux-${AZSH_ARCH}-static.tar.gz"
done
acheck

for AZSH_ARCH in $AZSH_ARCHES; do
	case $AZSH_ARCH in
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
	PVRF="${PVR}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	# release tarball has no top-level directory, so extract it manually
	S="${WORKDIR}/${P}-${AZSH_ARCH}"
	rm -rf "${S}" "${D}"
	mkdir -p "${S}"
	tar xf "${WORKDIR}/${PN}-v${PV}-linux-${AZSH_ARCH}-static.tar.gz" -C "${S}" || die

	cd "${S}"
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	install -m 755 azsh "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

	finalize
done
