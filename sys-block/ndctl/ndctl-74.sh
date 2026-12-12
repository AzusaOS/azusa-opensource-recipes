#!/bin/sh
source "../../common/init.sh"

get https://github.com/pmem/ndctl/archive/refs/tags/v${PV}.tar.gz
acheck


cd "${S}"

./git-version-gen

cd "${T}"

importpkg sys-apps/keyutils sys-apps/util-linux dev-libs/json-c dev-libs/iniparser

domeson --libdir=lib$LIB_SUFFIX -Drootprefix="/pkg/main/${PKG}.core.${PVRF}" -Dbashcompletiondir=/pkg/main/${PKG}.core.${PVRF}/share/bash-completion/completions -Ddocs=disabled -Dasciidoctor=disabled -Dsystemd=disabled -Diniparserdir=/pkg/main/dev-libs.iniparser.dev.${OS}.${ARCH}/include

finalize
