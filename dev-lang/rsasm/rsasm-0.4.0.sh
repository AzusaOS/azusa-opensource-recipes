#!/bin/sh
source "../../common/init.sh"

# prebuilt binaries: they are static, so nothing to rebuild or point at an
# Azusa ld.so. Package every arch the release provides in a single run
RSASM_ARCHES="x86_64 aarch64"

# fetch everything first, acheck disables networking
for RSASM_ARCH in $RSASM_ARCHES; do
	download "https://github.com/KarpelesLab/rsasm/releases/download/v${PV}/${PN}-v${PV}-linux-${RSASM_ARCH}.tar.gz"
done
acheck

# fixelf runs this machine's patchelf, whatever the arch being packaged
BUILD_ARCH="${ARCH}"

for RSASM_ARCH in $RSASM_ARCHES; do
	case $RSASM_ARCH in
		x86_64)
			ARCH=amd64
			;;
		aarch64)
			ARCH=arm64
			;;
	esac
	PVRF="${PVR}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	S="${WORKDIR}/${P}-${RSASM_ARCH}"
	rm -rf "${S}" "${D}"
	mkdir -p "${S}"
	tar xf "${WORKDIR}/${PN}-v${PV}-linux-${RSASM_ARCH}.tar.gz" -C "${S}" || die

	cd "${S}"
	DOC="${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${DOC}"
	install -m 755 bin/rsasm "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 README.md LICENSE "${DOC}/" || die
	cp -r docs examples "${DOC}/" || die

	# finalize, but fixelf with this machine's patchelf
	ARCH="${BUILD_ARCH}" fixelf
	organize
	archive
done
