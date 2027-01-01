# nvidia drivers

nvidia_download_redist() {
	case "$ARCH" in
		amd64)
			get https://developer.download.nvidia.com/compute/nvidia-driver/redist/nvidia_driver/linux-x86_64/nvidia_driver-linux-x86_64-${PV}-archive.tar.xz
			;;
		arm64)
			get https://developer.download.nvidia.com/compute/nvidia-driver/redist/nvidia_driver/linux-sbsa/nvidia_driver-linux-sbsa-${PV}-archive.tar.xz
			;;
		*)
			echo "Unsupported arch: $ARCH"
			exit 1
	esac
}

nvidia_process_redist() {
	# download version as redistribuable
	nvidia_download_redist

	nvidia_process
	finalize
	nvidia_also_arm64 redist
}

# On amd64, also package the arm64 driver of the same version when NVIDIA has
# one: its files are only copied and patched, which this machine's tools can
# do, while an emulated arm64 sandbox takes hours per version.
nvidia_also_arm64() {
	[ "$ARCH" = amd64 ] || return 0

	local url
	case "$1" in
		redist)
			url="https://developer.download.nvidia.com/compute/nvidia-driver/redist/nvidia_driver/linux-sbsa/nvidia_driver-linux-sbsa-${PV}-archive.tar.xz"
			;;
		xfree86)
			url="https://download.nvidia.com/XFree86/Linux-aarch64/${PV}/NVIDIA-Linux-aarch64-${PV}.run"
			;;
	esac
	if ! curl -sfIL -o /dev/null "$url"; then
		echo "nvidia: no aarch64 driver ${PV} upstream, amd64 only"
		return 0
	fi

	local BUILD_ARCH="$ARCH"
	ARCH=arm64
	LIB_SUFFIX=
	MULTILIB=no
	CHOST=aarch64-unknown-linux-gnu
	PVRF="${PVR}.${OS}.${ARCH}"
	PVF="${PV}.${OS}.${ARCH}"

	# a directory of its own: get sets S to the first one it finds
	rm -rf "${D}"
	mkdir -p "${WORKDIR}/arm64"
	cd "${WORKDIR}/arm64"
	S=
	nvidia_download_$1
	if [ "$1" = xfree86 ]; then
		nvidia_organize_xfree86
	fi
	nvidia_process

	# the kernel module sources and firmware (.any.any) came with amd64
	rm -rf "${D}/pkg/main/${PKG}.src.${PVR}.any.any" "${D}/pkg/main/${PKG}.data.${PVR}.any.any"

	# this machine's patchelf (fixelf) and ldconfig (archive). The latter
	# can't index aarch64 libraries: the package's .ld.so.cache is empty, as in
	# earlier arm64 packages, and azusa/ldso indexes them on arm64
	ARCH="$BUILD_ARCH" fixelf
	organize
	ARCH="$BUILD_ARCH" archive
}

nvidia_download_xfree86() {
	local NV_URI="https://download.nvidia.com/XFree86/"
	local NV_BASE

	case $ARCH in
		amd64)
			NV_BASE="NVIDIA-Linux-x86_64-${PV}"
			get "${NV_URI}Linux-x86_64/${PV}/${NV_BASE}.run"
			;;
		arm64)
			NV_BASE="NVIDIA-Linux-aarch64-${PV}"
			get "${NV_URI}Linux-aarch64/${PV}/${NV_BASE}.run"
			;;
		*)
			echo "Unsupported arch: $ARCH"
			exit 1
	esac

	# TODO might have a better way to extract this?
	chmod +x "${NV_BASE}.run"
	"./${NV_BASE}.run" --extract-only
	S="$PWD/${NV_BASE}"
}

nvidia_organize_xfree86() {
	# attempt to organize flat stuff from xfree86 distrib to something similar to redist
	cd "${S}"
	[ -d 32 ] && mv 32 lib32
	mkdir lib
	mv lib*.so* lib
	nvidia_mvto lib nvidia_drv.so
	mkdir -p man/man1
	mv *.1.gz man/man1
	mv .manifest MANIFEST
	nvidia_mvto bin nvidia-installer  nvidia-modprobe  nvidia-pcc  nvidia-persistenced  nvidia-settings  nvidia-xconfig
	nvidia_mvto sbin nvidia-bug-report.sh  nvidia-cuda-mps-control  nvidia-cuda-mps-server  nvidia-debugdump  nvidia-ngx-updater  nvidia-powerd  nvidia-smi
	nvidia_mvto wine _nvngx.dll  nvngx.dll  nvngx_dlssg.dll
	nvidia_mvto etc 10_nvidia.json 10_nvidia_wayland.json 15_nvidia_gbm.json 20_nvidia_xcb.json 20_nvidia_xlib.json nvidia-application-profiles-* nvidia-dbus.conf nvidia-drm-outputclass.conf nvidia.icd nvidia_icd.json nvidia_icd_vksc.json nvidia_layers.json
	nvidia_mvto share makeself-help-script.sh  makeself.sh  mkprecompiled  nvidia-settings.desktop  nvidia-settings.png  nvoptix.bin  sandboxutils-filelist.json
}

nvidia_process_xfree86() {
	nvidia_download_xfree86
	nvidia_organize_xfree86

	nvidia_process
	finalize
	nvidia_also_arm64 xfree86
}

nvidia_mvto() {
	local tgt="$1"
	shift

	while [ "$1" != "" ]; do
		[ -e "$1" ] && mkdir -p "$tgt" && mv -v $1 "$tgt"
		shift
	done
}

nvidia_process() {
	cd "$S"

	# the glvnd dispatch libs and the OpenCL ICD loader come from
	# media-libs/libglvnd and dev-libs/opencl-icd-loader; shipping them
	# here makes the two packages fight over the same sonames
	local sub
	for sub in lib lib32; do
		[ -d "$sub" ] || continue
		rm -fv "$sub"/libEGL.so.1* "$sub"/libGL.so.1* "$sub"/libGLESv1_CM.so.1* "$sub"/libGLESv2.so.2* \
			"$sub"/libGLX.so.0* "$sub"/libGLdispatch.so.0* "$sub"/libOpenGL.so.0* "$sub"/libOpenCL.so.1*
	done

	mkdir -p "${D}/pkg/main/${PKG}.libs.${PVRF}"
	mv lib "${D}/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX"
	for foo in "${D}/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX"/*.so.*; do
		ln -snf "$(basename "$foo")" "${foo%%.so.*}.so"
	done

	# lib32
	if [ -d lib32 ]; then
		mkdir -p "${D}/pkg/main/${PKG}.libs.${PVR}.${OS}.386"
		mv lib32 "${D}/pkg/main/${PKG}.libs.${PVR}.${OS}.386/lib"
		echo "Running ldconfig..."
		echo "/pkg/main/${PKG}.libs.${PVR}.${OS}.386/lib" >>"${D}/pkg/main/${PKG}.libs.${PVR}.${OS}.386/.ld.so.conf"
		/pkg/main/sys-libs.glibc.core.${OS}.${ARCH}/sbin/ldconfig --format=new -v -r "${D}" -C "/pkg/main/${PKG}.libs.${PVR}.${OS}.386/.ld.so.cache" -f "/pkg/main/${PKG}.libs.${PVR}.${OS}.386/.ld.so.conf" 
		for foo in "${D}/pkg/main/${PKG}.libs.${PVR}.${OS}.386/lib"/*.so.*; do
			ln -snf "$(basename "$foo")" "${foo%%.so.*}.so"
		done
	fi

	# sources (kernel, etc)
	nvidia_mvto "${D}/pkg/main/${PKG}.src.${PVR}.any.any" src kernel kernel-open
	# firmware
	nvidia_mvto "${D}/pkg/main/${PKG}.data.${PVR}.any.any" firmware
	# doc
	nvidia_mvto "${D}/pkg/main/${PKG}.doc.${PVRF}" README README.txt MANIFEST LICENSE CHANGELOG NVIDIA_Changelog docs man supported-gpus html
	# core
	nvidia_mvto "${D}/pkg/main/${PKG}.core.${PVRF}" etc share systemd tests wine
	# binaries
	mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/libexec"
	for bindir in bin sbin; do
		mkdir -p "${D}/pkg/main/${PKG}.core.${PVRF}/$bindir"
		for foo in $bindir/*; do
			[ -e "$foo" ] || continue
			case "$(file -b "$foo")" in
				ELF*)
					patchelf --add-rpath "/pkg/main/${PKG}.libs.${PVRF}/lib$LIB_SUFFIX" "$foo"
					;;
				*)
					# scripts (nvidia-bug-report.sh, and from 620.70 the 0644
					# nvidia-networking-bug-report.py): run by the wrapper below
					chmod +x "$foo"
			esac
			bfoo="$(basename "$foo")"

			mv -v "$foo" "${D}/pkg/main/${PKG}.core.${PVRF}/libexec"

			cat >"${D}/pkg/main/${PKG}.core.${PVRF}/$foo" <<EOF
#!/bin/sh
if [ -f /sys/module/nvidia/version ]; then
	NVIDIA_VERS="\$(cat /sys/module/nvidia/version)"
	if [ -d "/pkg/main/${PKG}.core.\${NVIDIA_VERS}" ]; then
		exec "/pkg/main/${PKG}.core.\${NVIDIA_VERS}/libexec/$bfoo" "\$@"
	fi
	echo >&2 "error: nvidia driver version \${NVIDIA_VERS} not supported, file a bug at https://github.com/AzusaOS/azusa-opensource-recipes/issues"
	exit 1
fi
# fallback
exec "/pkg/main/${PKG}.core.${PVRF}/libexec/$bfoo" "\$@"
EOF
			chmod +x "${D}/pkg/main/${PKG}.core.${PVRF}/$foo"
		done
	done
}
