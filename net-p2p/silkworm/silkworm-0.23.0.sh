#!/bin/sh
source "../../common/init.sh"

fetchgit https://github.com/erigontech/silkworm.git capi-${PV}

# gcc 15.2 ICEs (gimple_add_tmp_var) on co_await of a pointer-to-member call:
# make the task first, then await it
f="${S}/silkworm/rpc/json_rpc/request_handler.cpp"
# (three handle_request overloads: reply_json twice, stream once)
[ "$(grep -c 'co_await (rpc_api_\.\*handler)(' "$f")" = 3 ] || die "request_handler.cpp: expected 3 handler calls"
sed -i 's/^\( *\)co_await (rpc_api_\.\*handler)(\([^)]*\));/\1auto task = (rpc_api_.*handler)(\2);\n\1co_await std::move(task);/' "$f"
[ "$(grep -c 'co_await std::move(task);' "$f")" = 3 ] || die "request_handler.cpp: handler calls not all rewritten"

envcheck
# TODO find way to resolve conan deps or use system
# dev-cpp/abseil-cpp TODO find which version works

importpkg dev-libs/libgit2

export PATH="/pkg/main/dev-python.conan.mod.${OS}.${ARCH}/bin:$PATH"

cd "${T}"
CMAKE_TARGET_ALL=silkworm_capi docmake

finalize
