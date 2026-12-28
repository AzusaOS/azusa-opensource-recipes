#!/bin/sh

# make our bootstrap available (clang, etc)

if [ -f "/pkg/main/sys-devel.clang.core.${PV}.${OS}.${ARCH}/bin/clang" ]; then
	CC="/pkg/main/sys-devel.clang.core.${PV}.${OS}.${ARCH}/bin/clang"
	CXX="/pkg/main/sys-devel.clang.core.${PV}.${OS}.${ARCH}/bin/clang++"
	echo "llvm: CC=$CC"
	export PATH="/pkg/main/sys-devel.llvm.core.${PV}.${OS}.${ARCH}/bin:$PATH"
else
	CC="/pkg/main/sys-devel.llvm-bootstrap.data.${PV}.${OS}.${ARCH}/bin/clang"
	CXX="/pkg/main/sys-devel.llvm-bootstrap.data.${PV}.${OS}.${ARCH}/bin/clang++"
	export PATH="/pkg/main/sys-devel.llvm-bootstrap.data.${PV}.${OS}.${ARCH}/bin:$PATH"
	# the bootstrap clang++ links its own libc++, but the ld.so cache may pick an
	# older installed one (llvm-full) for the tools run during the build (tblgen)
	export LD_LIBRARY_PATH="/pkg/main/sys-devel.llvm-bootstrap.data.${PV}.${OS}.${ARCH}/lib$LIB_SUFFIX/${CHOST}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
	echo "llvm: using bootstrap for clang: $CC"
fi
export CC CXX

llvmgetfull() {
	CATEGORY=sys-devel PN=llvm get https://github.com/llvm/llvm-project/releases/download/llvmorg-${PV}/llvm-project-${PV}.src.tar.xz
}

llvmget() {
	case "$1" in
		"")
			llvmgetfull
			;;
		_*)
			# get full
			llvmgetfull
			S="$S/${1/_/}"
			;;
		runtimes)
			llvmgetfull
			S="$S/$1"
			;;
		*)
			for sub in "$@"; do
				if [ x"$S" = x ]; then
					S="$WORKDIR/$sub"
				fi
				get https://github.com/llvm/llvm-project/releases/download/llvmorg-${PV}/${sub}-${PV}.src.tar.xz
				mv -v "${sub}-${PV}.src" "$sub"
			done
			# enable llvm cmake
			ln -snfv "/pkg/main/sys-devel.llvm-cmake.src.${PV}.any.any/cmake" "$WORKDIR/cmake"
			;;
	esac
}

llvmbuild() {
	local LLVM_OPTS=(
		-DLLVM_INCLUDE_TESTS=OFF
		-DLLVM_LIBDIR_SUFFIX=${LIB_SUFFIX}

		-DLLVM_DIR=/pkg/main/sys-devel.llvm.dev.${PV}.${OS}.${ARCH}/lib$LIB_SUFFIX/cmake/llvm
		-DClang_DIR=/pkg/main/sys-devel.clang.dev.${PV}.${OS}.${ARCH}/lib$LIB_SUFFIX/cmake/clang

		-DLLVM_ENABLE_FFI=ON -DFFI_INCLUDE_DIR=/pkg/main/dev-libs.libffi.dev.${OS}.${ARCH}/include -DFFI_LIBRARY_DIR=/pkg/main/dev-libs.libffi.libs.${OS}.${ARCH}/lib$LIB_SUFFIX
	)

	docmake "${LLVM_OPTS[@]}" "$@"
}
