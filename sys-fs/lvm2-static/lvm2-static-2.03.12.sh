#!/bin/sh
source "../../common/init.sh"

get https://mirrors.kernel.org/sourceware/lvm2/LVM2.${PV}.tgz
acheck

cd "${T}"

importpkg dev-libs/libaio
export CFLAGS="$CPPFLAGS"

doconf --enable-static_link --disable-readline --disable-use-lvmlockd --disable-use-lvmpolld --disable-udev_sync --disable-udev_rules --disable-dbus-service --disable-selinux

make STATIC_LIBS="-lpthread -lm" interfacebuilddir="$PWD/libdm/ioctl"
make install DESTDIR="${D}"

# shared libdevmapper belongs to sys-fs/lvm2
find "${D}" -name "libdevmapper*.so*" -delete

finalize
