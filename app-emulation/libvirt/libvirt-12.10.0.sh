#!/bin/sh
source "../../common/init.sh"

get https://download.libvirt.org/${P}.tar.xz
acheck

cd "${T}"

importpkg sys-apps/attr sys-process/audit libtirpc dev-libs/json-c sys-fs/lvm2 libsasl2 dev-libs/libxml2 net-libs/gnutls sys-libs/libcap-ng dev-libs/libnl sys-apps/util-linux app-crypt/libmd net-libs/libssh2 net-libs/libssh

MESONOPTS=(
	-Dpackager=AZUSA
	-Ddriver_qemu=enabled
	-Ddocs=disabled
	-Dtests=disabled
	-Ddtrace=disabled
	-Dnbdkit=disabled
	-Dselinux=disabled
	-Drunstatedir=/run
)

domeson "${MESONOPTS[@]}"

finalize
