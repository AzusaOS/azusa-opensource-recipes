#!/bin/sh
source "../../common/init.sh"

get https://github.com/linux-pam/linux-pam/releases/download/v${PV}/Linux-PAM-${PV}.tar.xz
acheck

importpkg sys-libs/libxcrypt

cd "${T}"

export TIRPC_CFLAGS="-I/pkg/main/net-libs.libtirpc.dev.${OS}.${ARCH}/include/tirpc"

domeson -Dsecuredir="/pkg/main/${PKG}.libs.${PVRF}/security" -Ddocs=disabled -Daudit=disabled -Dselinux=disabled -Dexamples=false -Dlogind=disabled

# meson installs the headers in include/security; also expose them flat
for h in "${D}/pkg/main/${PKG}.core.${PVRF}/include/security/"*.h; do
	ln -s "security/$(basename "$h")" "${D}/pkg/main/${PKG}.core.${PVRF}/include/"
done

# pam_unix runs unix_chkpwd to check passwords against /etc/shadow (root only):
# upstream installs it without the setuid bit, distributions add it
chmod 4755 "${D}/pkg/main/${PKG}.core.${PVRF}/sbin/unix_chkpwd" || die

finalize
