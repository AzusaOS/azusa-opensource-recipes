ARCH=`uname -m`
BITS=`getconf LONG_BIT 2>/dev/null` || true
if [ -z "$BITS" ]; then
	# getconf can fail during a glibc bump: an older glibc's getconf (from
	# azusa/symlinks) with the new libc. The ELF class of a userland program
	# (od itself, through /proc/self/exe) tells the same: 1 is 32-bit
	case "$(od -An -tu1 -j4 -N1 /proc/self/exe | tr -d ' ')" in
		1) BITS=32 ;;
		*) BITS=64 ;;
	esac
fi
OS=`uname -s | tr A-Z a-z`
MULTILIB=no

case $ARCH in
	i?86)
		ARCH=386
		LIB_SUFFIX=
		CHOST="i686-pc-linux-gnu"
		BITS=32
		;;
	x86_64)
		if [ $BITS -eq 32 ]; then
			# let's force uname -m to be 32bits
			exec setarch i686 /bin/bash "$0" "$@"
			exit 1
		else
			ARCH=amd64
			MULTILIB=yes
			LIB_SUFFIX=64
			CHOST="x86_64-pc-linux-gnu"
		fi
		;;
	aarch64)
		ARCH=arm64
		LIB_SUFFIX=
		CHOST="aarch64-unknown-linux-gnu"
		;;
	armv7*|armv8l)
		# 32-bit arm (armv8l: an arm64 kernel running 32-bit code under setarch linux32)
		ARCH=arm
		LIB_SUFFIX=
		CHOST="armv7a-unknown-linux-gnueabihf"
		BITS=32
		;;
	ppc64le)
		ARCH=ppc64le
		LIB_SUFFIX=
		CHOST="ppc64le-unknown-linux-gnu"
		;;
	*)
		echo "Unsupported arch: $ARCH"
		exit 1
esac

# chost_for_arch is a simple helper for when we need the chost of a given arch
chost_for_arch() {
	case "$1" in
		i?86|386)
			echo i686-pc-linux-gnu
			return
			;;
		x86_64|amd64)
			echo x86_64-pc-linux-gnu
			return
			;;
		aarch64|arm64)
			echo aarch64-unknown-linux-gnu
			return
			;;
		arm|armv7*|armv8l)
			echo armv7a-unknown-linux-gnueabihf
			return
			;;
		ppc64le)
			echo ppc64le-unknown-linux-gnu
			return
			;;
		*)
			echo "Unsupported arch: $1"
			exit 1
	esac
}

# armv7-unknown-linux-gnueabi
