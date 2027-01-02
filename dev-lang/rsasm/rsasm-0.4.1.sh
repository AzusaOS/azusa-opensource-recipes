#!/bin/sh
source "../../common/init.sh"

# prebuilt binaries: they are static, so nothing to rebuild or point at an
# Azusa ld.so. apkg-build (0.6.4+) only exports the packages of the arch being
# built, so each arch is its own run
case "${ARCH}" in
	amd64)
		RSASM_ARCH=x86_64
		;;
	arm64)
		RSASM_ARCH=aarch64
		;;
	*)
		die "no ${PN} release for ${ARCH}"
		;;
esac

download "https://github.com/KarpelesLab/rsasm/releases/download/v${PV}/${PN}-v${PV}-linux-${RSASM_ARCH}.tar.gz"
acheck

S="${WORKDIR}/${P}-${RSASM_ARCH}"
rm -rf "${S}"
mkdir -p "${S}"
tar xf "${WORKDIR}/${PN}-v${PV}-linux-${RSASM_ARCH}.tar.gz" -C "${S}" || die

cd "${S}"
DOC="${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${DOC}"
install -m 755 bin/rsasm "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
install -m 644 README.md LICENSE "${DOC}/" || die
cp -r docs examples "${DOC}/" || die

finalize
