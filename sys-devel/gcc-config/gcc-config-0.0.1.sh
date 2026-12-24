#!/bin/sh
source "../../common/init.sh"

TZ=`date +%Y%m%d`
MY_PVR="${PVR}.${TZ}.${OS}.${ARCH}"

mkdir -p "${D}/pkg/main/${PKG}.core.${MY_PVR}"
cd "${D}/pkg/main/${PKG}.core.${MY_PVR}"

mkdir gcc-config
for pn in $(apkg_ctl -platform "${OS}.${ARCH}" packages -a sys-devel.gcc.dev. | cut -f1); do
	CFG="/pkg/main/${pn}/gcc-config"
	if [ ! -d "$CFG" ]; then
		continue
	fi
	cp -vf "$CFG"/* gcc-config
done

archive
