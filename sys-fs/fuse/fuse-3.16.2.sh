#!/bin/sh
source "../../common/init.sh"

get https://github.com/libfuse/libfuse/releases/download/${P}/${P}.tar.gz
acheck

cd "${S}"

# disable examples
echo -n >example/meson.build

cd "${T}"

domeson -Duseroot=false
# -Dudevrulesdir="/path/to/udev/rules.d"

# useroot=false skips install_helper.sh's chown/chmod: fusermount3 must be
# setuid root so that users can mount
chmod 4755 "${D}/pkg/main/${PKG}.core.${PVRF}/bin/fusermount3" || die

finalize
