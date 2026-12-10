#!/bin/sh
source "../../common/init.sh"

inherit waf

get https://download.drobilla.net/${P}.tar.bz2
acheck

cd "${T}"

dowaf

finalize
