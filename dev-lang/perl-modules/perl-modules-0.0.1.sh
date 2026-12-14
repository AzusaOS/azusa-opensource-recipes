#!/bin/sh
source ../../common/init.sh
inherit perl

# this will compile & generate perl-modules package for each listed version of perl

for PERL_VERSION in $PERL_VERSIONS; do
	echo "Generating for $PERL_VERSION ..."

	TARGET="${D}/pkg/main/${PKG}.core.${PERL_VERSION}"
	mkdir -p "${TARGET}"

	# generate path from /pkg/main/dev-lang.perl.mod.${PERL_VERSION}

	MODP="/pkg/main/dev-lang.perl.mod.${PERL_VERSION}.${OS}.${ARCH}"
	cp -rsf "$MODP"/* "$TARGET"

	# locate packages
	# the module packages: ask the apkg daemon (its ioctls, through apkg-ctl:
	# the current version of each, unsigned packages loaded with apkg-build
	# --unsigned included); else the list rebuild_lang.sh wrote; else the DB
	PKGLIST="$(apkg_ctl -platform "${OS}.${ARCH}" packages \
		| cut -f1 | grep -F ".perl${PERL_VERSION}.${OS}.${ARCH}" | grep -F ".mod.")" || true
	MODLIST="${FILESDIR}/modlist-perl${PERL_VERSION}.${OS}.${ARCH}.txt"
	if [ -z "$PKGLIST" ] && [ -f "$MODLIST" ]; then
		PKGLIST="$(cat "$MODLIST")"
	fi
	if [ -z "$PKGLIST" ]; then
		PKGLIST="$(curl -s "http://localhost:100/apkgdb/main?action=list&sub=${OS}.${ARCH}" | grep "perl$PERL_VERSION")"
	fi

	for pn in $PKGLIST; do
		p=/pkg/main/${pn}
		t=`echo "$pn" | cut -d. -f3`

		if [ x"$t" != x"mod" ]; then
			# skip if not a module
			continue
		fi

		# copy
		echo " * Module: $pn"
		cp -rsfT "${p}" "${TARGET}"
	done
done

finalize
