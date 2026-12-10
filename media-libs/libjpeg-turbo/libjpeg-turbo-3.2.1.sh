#!/bin/sh
source "../../common/init.sh"

get https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/${PV}/${P}.tar.gz
acheck

cd "${T}"

docmake

finalize
