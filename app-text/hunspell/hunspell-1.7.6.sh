#!/bin/sh
source "../../common/init.sh"

get https://github.com/hunspell/hunspell/archive/v${PV}.tar.gz ${P}.tar.gz
acheck

cd "${S}"

# po/ ships gettext 0.18 infrastructure that mismatches current macros; NLS is off anyway
sed -i '/^SUBDIRS/s/ po\b//' Makefile.am
aautoreconf

cd "${T}"

# po/Makefile.in.in ships from gettext 0.18, mismatching current gettext macros
doconf --disable-nls

make
make install DESTDIR="${D}"

finalize
