#!/bin/sh
source "../../common/init.sh"

# zig needs one exact LLVM major: 0.14 is built against LLVM 19 (llvm-full)
LLVM="/pkg/main/sys-devel.llvm-full"

get https://github.com/ziglang/zig/archive/refs/tags/${PV}.tar.gz ${P}.tar.gz
acheck

export PATH="${LLVM}.core.19.1.5.${OS}.${ARCH}/bin:$PATH"

cd "${T}"

docmake -DCMAKE_PREFIX_PATH="${LLVM}.core.19.1.5.${OS}.${ARCH};${LLVM}.libs.19.1.5.${OS}.${ARCH}" \
	-DZIG_SHARED_LLVM=ON \
	-DCLANG_INCLUDE_DIRS="${LLVM}.core.19.1.5.${OS}.${ARCH}/include" \
	-DLLD_INCLUDE_DIRS="${LLVM}.core.19.1.5.${OS}.${ARCH}/include"

finalize
