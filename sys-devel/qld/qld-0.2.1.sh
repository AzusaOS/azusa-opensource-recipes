#!/bin/sh
source "../../common/init.sh"

# prebuilt binaries: qld needs rust 1.95, more than our rust. The Linux release
# binaries are static (libc-free "fullrust"): package every arch the release
# provides in a single run
QLD_ARCHES="x86_64 aarch64"

# fetch everything first, acheck disables networking
for QLD_ARCH in $QLD_ARCHES; do
	download "https://github.com/KarpelesLab/qld/releases/download/v${PV}/${P}-${QLD_ARCH}-unknown-linux-fullrust.tar.gz"
done
acheck

# fixelf runs this machine's patchelf, whatever the arch being packaged
BUILD_ARCH="${ARCH}"

for QLD_ARCH in $QLD_ARCHES; do
	case $QLD_ARCH in
		x86_64)
			ARCH=amd64
			;;
		aarch64)
			ARCH=arm64
			;;
	esac
	PVRF="${PVR}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	S="${WORKDIR}/${P}-${QLD_ARCH}-unknown-linux-fullrust"
	rm -rf "${S}" "${D}"
	tar xf "${WORKDIR}/${P}-${QLD_ARCH}-unknown-linux-fullrust.tar.gz" -C "${WORKDIR}" || die

	cd "${S}"
	DOC="${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}" "${DOC}"
	# bin/ld.qld (clang -fuse-ld=qld) and libexec/qld/ld (gcc -B) link to bin/qld
	cp -a bin libexec "${D}/pkg/main/${PKG}.core.${PVRF}/" || die
	install -m 644 README.md LICENSE "${DOC}/" || die

	# finalize, but fixelf with this machine's patchelf
	ARCH="${BUILD_ARCH}" fixelf
	organize
	archive
done
