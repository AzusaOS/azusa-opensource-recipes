#!/bin/sh
source "../../common/init.sh"

get https://github.com/polkit-org/polkit/archive/refs/tags/${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

importpkg expat sys-libs/pam dev-lang/duktape dev-libs/glib

domeson --sysconfdir=/etc --localstatedir=/var \
	-Dsession_tracking=ConsoleKit -Dauthfw=pam -Dos_type=gentoo \
	-Dexamples=false -Dtests=false -Dintrospection=false -Dgtk_doc=false -Dman=false -Dgettext=true

wipesuid
finalize
