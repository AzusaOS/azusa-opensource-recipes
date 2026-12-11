#!/bin/sh
source "../../common/init.sh"

get https://github.com/ibus/ibus/releases/download/${PV}/${P}.tar.gz
acheck

# skip the vapi bindings (vapigen fails on IBus-1.0.gir)
sed -i -e "/^\t\$(VALA_DIR) \\\\$/d" "${S}/bindings/Makefile.in"
# the tarball ships ui/gtk3/panel.c generated with appindicator (needs
# libdbusmenu): have valac regenerate the ibus-ui-gtk3 sources without it
rm -f "${S}/ui/gtk3/panel.c" "${S}/ui/gtk3/ibus_ui_gtk3_vala.stamp"
export VALAC="/pkg/main/dev-lang.vala.core.${OS}.${ARCH}/bin/valac"

cd "${T}"

importpkg dev-lang/vala zlib dev-libs/wayland libbsd app-arch/bzip2 uuid xi

doconf --disable-appindicator --disable-systemd-services --with-unicode-emoji-dir=/pkg/main/app-i18n.unicode-emoji.core.${OS}.${ARCH}/share/unicode/emoji --with-emoji-annotation-dir=/pkg/main/app-i18n.unicode-cldr.core.${OS}.${ARCH}/share/unicode/cldr/common/annotations --with-ucd-dir=/pkg/main/app-i18n.unicode-ucd.core.${OS}.${ARCH}/share/unicode/ucd

make
make install DESTDIR="${D}"

finalize
