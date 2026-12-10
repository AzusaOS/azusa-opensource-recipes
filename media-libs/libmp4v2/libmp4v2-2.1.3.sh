#!/bin/sh
source "../../common/init.sh"

# maintained fork of the abandoned google-code mp4v2
get https://github.com/enzo1982/mp4v2/releases/download/v${PV}/mp4v2-${PV}.tar.bz2
acheck

cd "${T}"

docmake -DBUILD_SHARED=ON -DBUILD_UTILS=ON

finalize
