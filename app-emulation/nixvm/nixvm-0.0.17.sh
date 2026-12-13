#!/bin/sh
source "../../common/init.sh"

# prebuilt static binaries (fullrust, no libc): package every supported arch in a single run
NIXVM_ARCHES="x86_64 aarch64"

# fetch everything first, acheck disables networking
for NIXVM_ARCH in $NIXVM_ARCHES; do
	download "https://github.com/KarpelesLab/nixvm/releases/download/v${PV}/${PN}-v${PV}-linux-${NIXVM_ARCH}.tar.gz"
done
acheck

for NIXVM_ARCH in $NIXVM_ARCHES; do
	case $NIXVM_ARCH in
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
	S="${WORKDIR}/${P}-${NIXVM_ARCH}"
	rm -rf "${S}" "${D}"
	mkdir -p "${S}"
	tar xf "${WORKDIR}/${PN}-v${PV}-linux-${NIXVM_ARCH}.tar.gz" -C "${S}" || die

	cd "${S}"
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	install -m 755 bin/nixvm bin/run-elf bin/run-elf-x86 "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

	finalize
done
