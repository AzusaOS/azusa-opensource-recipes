#!/bin/sh
source "../../common/init.sh"

get https://github.com/rust-lang/${PN}/archive/${PV}.tar.gz ${P}.tar.gz
envcheck

cd "${S}"

cargo install --path "${S}" --root "${D}/pkg/main/${PKG}.core.${PVRF}"

fixelf
archive
