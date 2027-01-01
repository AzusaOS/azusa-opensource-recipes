#!/bin/bash
source "../../common/init.sh"

TZ=`date +%Y%m%d`
MY_PVR="${PVR}.${TZ}.${OS}.${ARCH}"

mkdir -p "${D}/pkg/main/${PKG}.data.${MY_PVR}"
cd "${D}/pkg/main/${PKG}.data.${MY_PVR}"

# possible libs directories
LIBS="lib lib32 lib64"

mkdir etc
ln -s /pkg/main/sys-libs.glibc.dev.${OS}.${ARCH}/etc/rpc etc/rpc

scanlibs() {
	# every version of every libs package of platform $1, from the apkg daemon
	local list
	list="$(apkg_ctl -platform "$1" packages -a)" || die "apkg-ctl failed for $1"
	# glibc is left out here and added below by its unversioned path
	for pn in $(echo "$list" | awk -F'\t' '$2 ~ /\.libs$/ && $1 !~ /busybox/ && $2 != "sys-libs.glibc.libs" { print $1 }'); do
		p=/pkg/main/${pn}
		echo -ne "\rScanning: $pn\033[K"
		if [ ! -f "${p}/.ld.so.cache" ]; then
			# only issue warning if there is no such file in latest version too
			pt="/pkg/main/$(echo "$pn" | cut -d. -f1-3).$1"
			if [ ! -f "${pt}/.ld.so.cache" ]; then
				echo -e "\rMissing ld config file: $pn"
			fi
		fi
		for foo in $LIBS; do
			if [ -d "${p}/$foo" -a ! -L "${p}/$foo" ]; then
				echo "${p}/$foo" >>etc/ld.so.conf.tmp
				if [ -d "${p}/$foo/$2" ]; then
					# some libs use this kind of paths for special libs
					echo "${p}/$foo/$2" >>etc/ld.so.conf.tmp
				fi
			fi
		done
	done

	# glibc: only the current one, by the unversioned path every program's
	# interpreter goes through, so that ld.so and libc.so.6 always match (a
	# new ld.so with an older libc aborts with "stack smashing detected").
	# Appended last, so first after the tac below. ldconfig also adds its
	# own (versioned) slibdir, but as the same directory it is dropped.
	for foo in $LIBS; do
		if [ -d "/pkg/main/sys-libs.glibc.libs.$1/$foo" ]; then
			echo "/pkg/main/sys-libs.glibc.libs.$1/$foo" >>etc/ld.so.conf.tmp
		fi
	done
}

case $ARCH in
	amd64)
		# amd64 → also scan 32bits libs (scan first so they are lower priority)
		scanlibs "${OS}.386" "i686-pc-linux-gnu"
		;;
esac

scanlibs "${OS}.${ARCH}" "$CHOST"

# reverse order in ld.so.conf so newer versions are on top and taken in priority
tac etc/ld.so.conf.tmp >etc/ld.so.conf
rm etc/ld.so.conf.tmp

echo
echo "Generating ld.so.cache..."
if [ -f /pkg/main/sys-libs.glibc.core.${OS}.${ARCH}/sbin/ldconfig ]; then
	/pkg/main/sys-libs.glibc.core.${OS}.${ARCH}/sbin/ldconfig -X -C etc/ld.so.cache -f etc/ld.so.conf
else
	# can't be helped...?
	ldconfig -X -C etc/ld.so.cache -f etc/ld.so.conf
fi

archive
