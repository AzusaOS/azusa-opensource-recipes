#!/bin/sh
source "../../common/init.sh"

get https://www.freedesktop.org/software/colord/releases/${P}.tar.xz
acheck

# sqlite: src/cd-common.h includes sqlite3.h, also in targets that don't
# declare the sqlite dependency (the scanner plugin)
importpkg media-libs/lcms dev-db/sqlite

# msgfmt needs polkit's ITS rules to translate the .policy file
export GETTEXTDATADIRS="/pkg/main/sys-auth.polkit.core.${OS}.${ARCH}/share/gettext"

cd "${T}"

domeson -Dsystemd=false -Ddaemon_user=colord

finalize
