#!/bin/sh
source "../../common/init.sh"

get https://lv2plug.in/spec/${P}.tar.xz
acheck

cd "${T}"

domeson -Ddocs=disabled

finalize
