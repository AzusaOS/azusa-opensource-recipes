#!/bin/sh
source "../../common/init.sh"

get https://github.com/lxc/lxc/releases/download/v${PV}/${P}.tar.gz
acheck

cd "${T}"

importpkg sys-libs/libcap sys-libs/libseccomp dev-libs/openssl sys-libs/pam

domeson --sysconfdir=/etc --localstatedir=/var \
	-Dinit-script=sysvinit -Dman=false -Dapi-docs=false -Dexamples=false -Dtests=false \
	-Dapparmor=false -Dselinux=false -Ddbus=false -Dio-uring-event-loop=false \
	-Dinstall-init-files=false -Dinstall-state-dirs=false -Dspecfile=false

finalize
