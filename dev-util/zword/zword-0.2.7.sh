#!/bin/sh
source "../../common/init.sh"

# prebuilt binaries: zword needs rust 1.98, more than our rust. They link glibc
# dynamically: package every arch the release provides in a single run, and
# point each at its arch's Azusa ld.so
ZWORD_ARCHES="x86_64 aarch64"

# fetch everything first, acheck disables networking
for ZWORD_ARCH in $ZWORD_ARCHES; do
	download "https://github.com/sai2fast/zword/releases/download/v${PV}/${PN}-v${PV}-${ZWORD_ARCH}-unknown-linux-gnu.tar.gz"
done
acheck

# fixelf runs this machine's patchelf, whatever the arch being packaged
BUILD_ARCH="${ARCH}"

for ZWORD_ARCH in $ZWORD_ARCHES; do
	case $ZWORD_ARCH in
		x86_64)
			ARCH=amd64
			;;
		aarch64)
			ARCH=arm64
			;;
	esac
	PVRF="${PVR}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	S="${WORKDIR}/${PN}-v${PV}-${ZWORD_ARCH}-unknown-linux-gnu"
	rm -rf "${S}" "${D}"
	tar xf "${WORKDIR}/${PN}-v${PV}-${ZWORD_ARCH}-unknown-linux-gnu.tar.gz" -C "${WORKDIR}" || die

	cd "${S}"
	DOC="${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${DOC}"
	install -m 755 zword zword-mcp "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 README.md LICENSE SECURITY.md CHANGELOG.md THIRD-PARTY-NOTICES.txt "${DOC}/" || die
	# the agent skill and MCP client examples, next to the guides
	cp -r docs examples skills benchmarks "${DOC}/" || die

	# finalize, but fixelf with this machine's patchelf
	ARCH="${BUILD_ARCH}" fixelf
	organize
	archive
done
