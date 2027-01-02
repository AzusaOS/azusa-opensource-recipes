#!/bin/sh
source "../../common/init.sh"

# prebuilt static binaries (fullrust, no libc). apkg-build (0.6.4+) only exports
# the packages of the arch being built, so each arch is its own run
case "${ARCH}" in
	amd64)
		NIXVM_ARCH=x86_64
		;;
	arm64)
		NIXVM_ARCH=aarch64
		;;
	*)
		die "no ${PN} release for ${ARCH}"
		;;
esac

download "https://github.com/KarpelesLab/nixvm/releases/download/v${PV}/${PN}-v${PV}-linux-${NIXVM_ARCH}.tar.gz"
acheck

# release tarball has no top-level directory, so extract it manually
S="${WORKDIR}/${P}-${NIXVM_ARCH}"
rm -rf "${S}"
mkdir -p "${S}"
tar xf "${WORKDIR}/${PN}-v${PV}-linux-${NIXVM_ARCH}.tar.gz" -C "${S}" || die

cd "${S}"
mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
install -m 755 bin/nixvm bin/run-elf bin/run-elf-x86 "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

finalize
