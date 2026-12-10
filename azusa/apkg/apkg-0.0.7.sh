#!/bin/sh
source "../../common/init.sh"

# prebuilt static binaries: package every supported arch in a single run
APKG_ARCHES="x86_64 aarch64 i686 armv7"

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

	# apkg packages are versioned by the build timestamp baked into the binary
	# (commit based, so identical across arches), not by the upstream version
	# (eg. /pkg/main/azusa.apkg.core.20241208091233.linux.amd64)
	if [ -z "$APKG_TS" ]; then
		APKG_TS="$(LC_ALL=C tr -cs '[:print:]' '\n' <apkg | grep -xE '20[0-9]{12}')" || die "build timestamp not found in apkg binary"
		[ "$(echo "$APKG_TS" | wc -l)" = 1 ] || die "multiple timestamps found in apkg binary: $APKG_TS"
	fi
	PVRF="${APKG_TS}.${OS}.${ARCH}"
	PVF="${APKG_TS}.${OS}.${ARCH}"

	# apkg itself at the package root (makeroot.sh copies
	# /pkg/main/azusa.apkg.core.linux.<arch>/apkg), its tools in bin/
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/bin" "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}"
	install -m 755 apkg "${D}/pkg/main/${PKG}.core.${PVRF}/" || die
	install -m 755 apkg-convert apkg-index "${D}/pkg/main/${PKG}.core.${PVRF}/bin/" || die
	install -m 644 README.md LICENSE "${D}/pkg/main/${PKG}.doc.${PVRF}/share/doc/${PN}/" || die

	finalize
done
