#!/bin/sh
source "../../common/init.sh"

acheck

# let's generate /usr/share/fonts
mkdir -pv "${D}/pkg/main/${PKG}.data.symlinks.${PVRF}"

apkg_ctl -platform "${OS}.${ARCH}" packages \
	| awk -F'\t' '$2 ~ /\.fonts$/ && $2 !~ /^app-text\.texlive-texmf\./ { print $2 }' \
	| while read foo; do
	ln -snf "/pkg/main/$foo.${OS}.${ARCH}" "${D}/pkg/main/${PKG}.data.symlinks.${PVRF}/$foo"
done

ln -snfT "${D}/pkg/main/${PKG}.data.symlinks.${PVRF}" /usr/share/fonts # will replace existing symlink

# let's generate cache
rm -fr /var/cache/fontconfig
mkdir /var/cache/fontconfig

"/pkg/main/media-libs.fontconfig.core.${OS}.${ARCH}/bin/fc-cache" --system-only -v

# move it
mkdir -pv "${D}/pkg/main/${PKG}.data.cache.${PVRF}"
mv -vT /var/cache/fontconfig "${D}/pkg/main/${PKG}.data.cache.${PVRF}/fontconfig"

archive
