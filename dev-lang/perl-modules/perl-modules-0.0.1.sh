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
	# rebuild_lang.sh (perl rebuilt with apkg-build, modules not published
	# yet) provides the list of module packages; otherwise ask the DB
	MODLIST="${FILESDIR}/modlist-perl${PERL_VERSION}.${OS}.${ARCH}.txt"
	if [ -f "$MODLIST" ]; then
		PKGLIST="$(cat "$MODLIST")"
	else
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
