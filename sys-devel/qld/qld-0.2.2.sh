#!/bin/sh
source "../../common/init.sh"

# prebuilt binaries: qld needs rust 1.95, more than our rust. The Linux release
# binaries are static (libc-free "fullrust"). apkg-build (0.6.4+) only exports
# the packages of the arch being built, so each arch is its own run
case "${ARCH}" in
	amd64)
		QLD_ARCH=x86_64
		;;
	arm64)
		QLD_ARCH=aarch64
		;;
	*)
		die "no ${PN} release for ${ARCH}"
		;;
esac

download "https://github.com/KarpelesLab/qld/releases/download/v${PV}/${P}-${QLD_ARCH}-unknown-linux-fullrust.tar.gz"
acheck

S="${WORKDIR}/${P}-${QLD_ARCH}-unknown-linux-fullrust"
rm -rf "${S}"
tar xf "${WORKDIR}/${P}-${QLD_ARCH}-unknown-linux-fullrust.tar.gz" -C "${WORKDIR}" || die

cd "${S}"
DOC="${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}" "${DOC}"
# bin/ld.qld (clang -fuse-ld=qld) and libexec/qld/ld (gcc -B) link to bin/qld
cp -a bin libexec "${D}/pkg/main/${PKG}.core.${PVRF}/" || die
install -m 644 README.md LICENSE "${DOC}/" || die

finalize
