#!/bin/bash
# Rebuild a language and all its modules with apkg-build, as one set:
#   python: dev-lang/python, dev-lang/python-modules, dev-python/* and $PYTHON_MODS
#   perl:   dev-lang/perl,   dev-lang/perl-modules,   dev-perl/*   and $PERL_MODS
#
# Usage: ./rebuild_lang.sh python|perl [--arch ARCH] [-V VERSION] [--extras] [--force]
#   --arch     amd64 (default), 386 or arm64
#   -V         the language version (default: the one in common/python.sh / common/perl.sh)
#   --extras   also rebuild packages from other categories that ship modules (pytorch, opencv...)
#   --force    copy the result to /tmp/apkg even if some modules failed
#
# Every build sees what was built before through --unsigned. Modules depend on
# each other, so they are built in passes: each pass tries every module not
# built yet, and the modules package (the finder listing all modules) is
# regenerated along the way, until a pass builds nothing new.
#
# The packages go to ~/.cache/apkg-build/rebuild/<lang>-<version>.<arch>.
# They are copied to /tmp/apkg (to be published) only once the language and
# all its modules are built, since a language without its modules is broken.
# Re-running resumes: what is listed in done.txt is not built again.

set -o pipefail
cd "$(dirname "$0")" || exit 1
R="$PWD"

B=/pkg/main/azusa.apkg-build.core.linux.amd64/bin/apkg-build
CTL=/pkg/main/azusa.apkg.core.linux.amd64/bin/apkg-ctl

LANG_NAME="$1"; shift || true
ARCH=amd64
VER=""
EXTRAS=0
FORCE=0
while [ $# -gt 0 ]; do
	case "$1" in
		--arch) ARCH="$2"; shift ;;
		-V) VER="$2"; shift ;;
		--extras) EXTRAS=1 ;;
		--force) FORCE=1 ;;
		-h|--help) sed -n '2,22p' "$0"; exit 0 ;;
		*) echo "unknown option $1" >&2; exit 1 ;;
	esac
	shift
done

case "$LANG_NAME" in
	python)
		CORE=dev-lang/python; MODPKG=dev-lang/python-modules; CAT=dev-python
		CONF=common/python.sh; VARNAME=PYTHON_VERSIONS; EXTRAVAR=PYTHON_MODS; TAG=py
		# build-system modules most others need, first
		BOOT="flit_core setuptools wheel pip packaging pyproject-hooks installer setuptools_scm
			trove-classifiers pluggy pathspec hatchling hatch_vcs poetry_core Cython typing_extensions
			pyproject-metadata meson-python"
		;;
	perl)
		CORE=dev-lang/perl; MODPKG=dev-lang/perl-modules; CAT=dev-perl
		CONF=common/perl.sh; VARNAME=PERL_VERSIONS; EXTRAVAR=PERL_MODS; TAG=perl
		BOOT="Module-Build"
		;;
	*) sed -n '2,22p' "$0"; exit 1 ;;
esac

# the version the module recipes build for comes from common/<lang>.sh
CONFVER="$(sed -n "s/^${VARNAME}=\"\(.*\)\"/\1/p" "$CONF")"
[ -n "$VER" ] || VER="$CONFVER"
if [ "$VER" != "$CONFVER" ]; then
	echo "$CONF has $VARNAME=\"$CONFVER\": set it to \"$VER\" first (the module recipes build for that list)" >&2
	exit 1
fi
[ -f "$CORE/${CORE#*/}-$VER.sh" ] || { echo "no recipe $CORE/${CORE#*/}-$VER.sh" >&2; exit 1; }

OUT="$HOME/.cache/apkg-build/rebuild/$LANG_NAME-$VER.$ARCH"
PKGS="$OUT/packages"
LOGS="$OUT/logs"
mkdir -p "$PKGS" "$LOGS"
touch "$OUT/done.txt"
MODLIST="$R/$MODPKG/files/modlist-$TAG$VER.linux.$ARCH.txt"

log() { echo "$(date '+%F %T') $*" | tee -a "$OUT/rebuild.log"; }
isdone() { grep -qx "$1" "$OUT/done.txt"; }

build() { # build cat/pkg [apkg-build args...]: 0 on success
	local cp="$1"; shift
	local U=()
	ls "$PKGS"/*.squashfs >/dev/null 2>&1 && U=(--unsigned "$PKGS")
	"$B" build --arch "$ARCH" --out-dir "$PKGS" "${U[@]}" "$@" "$cp" </dev/null >"$LOGS/${cp//\//_}.log" 2>&1
}

# the module packages for this version: the published ones (when this version
# was published before) overridden by the ones built here, the newest of each
make_modlist() {
	{
		"$CTL" -platform "linux.$ARCH" packages 2>/dev/null | cut -f1 \
			| grep -E "\.mod\..*\.$TAG${VER//./\\.}\.linux\.$ARCH$" | sed 's/^/0 /'
		ls "$PKGS" | grep -E "\.mod\..*\.$TAG${VER//./\\.}\.linux\.$ARCH\.squashfs$" | sed 's/\.squashfs$//; s/^/1 /'
	} | grep -v "^. ${CORE/\//.}\." \
		| awk '{split($2, f, "."); print f[1] "." f[2] "\t" $1 "\t" $2}' \
		| sort -t$'\t' -k1,1 -k2,2n -k3,3V | awk -F'\t' '{last[$1]=$3} END {for (k in last) print last[k]}' \
		| sort >"$MODLIST"
}

regen_modules() {
	make_modlist
	log "regenerating $MODPKG ($(wc -l <"$MODLIST") modules)"
	if build "$MODPKG"; then
		return 0
	fi
	log "FAILED: $MODPKG (see $LOGS/${MODPKG//\//_}.log)"
	return 1
}

# 1. the language itself
if ! isdone "$CORE"; then
	log "building $CORE $VER for $ARCH"
	build "$CORE" -V "$VER" || { log "FAILED: $CORE (see $LOGS/${CORE//\//_}.log)"; exit 1; }
	echo "$CORE" >>"$OUT/done.txt"
fi
regen_modules || exit 1

# 2. the modules
TODO=()
for d in $CAT/*/; do
	d="${d%/}"
	ls "$d"/*.sh >/dev/null 2>&1 || ls "$d"/build.toml >/dev/null 2>&1 || continue
	TODO+=("$d")
done
for d in $(. "$CONF"; eval echo "\$$EXTRAVAR"); do
	[ -d "$d" ] && [[ "$d" != $CAT/* ]] && TODO+=("$d")
done
if [ $EXTRAS = 1 ]; then
	for d in $("$CTL" -platform "linux.$ARCH" packages 2>/dev/null | cut -f1 \
			| grep -E "\.mod\..*\.$TAG${VER//./\\.}\.linux\.$ARCH$" | cut -d. -f1-2 | sort -u | tr . /); do
		[ -d "$d" ] && [[ "$d" != $CAT/* ]] && [ "$d" != "$CORE" ] && TODO+=("$d")
	done
fi
# bootstrap modules first, then the rest, no duplicates
ORDERED=()
for b in $BOOT; do
	for d in "${TODO[@]}"; do [ "$d" = "$CAT/$b" ] && ORDERED+=("$d"); done
done
for d in "${TODO[@]}"; do
	case " ${ORDERED[*]} " in *" $d "*) ;; *) ORDERED+=("$d") ;; esac
done
log "${#ORDERED[@]} modules to build for $LANG_NAME $VER ($ARCH)"

pass=0
while :; do
	pass=$((pass + 1))
	built=0; since_regen=0; failed=()
	for cp in "${ORDERED[@]}"; do
		isdone "$cp" && continue
		if build "$cp"; then
			log "pass $pass: built $cp"
			echo "$cp" >>"$OUT/done.txt"
			built=$((built + 1)); since_regen=$((since_regen + 1))
			# let the next modules find the new ones
			if [ $since_regen -ge 10 ]; then
				regen_modules && since_regen=0
			fi
		else
			failed+=("$cp")
		fi
	done
	[ $since_regen -gt 0 ] && regen_modules
	log "pass $pass: built $built, ${#failed[@]} failed"
	[ ${#failed[@]} = 0 ] && break
	[ $built = 0 ] && break
done

printf '%s\n' "${failed[@]}" | grep . >"$OUT/failed.txt"
if [ ${#failed[@]} -gt 0 ]; then
	log "these modules did not build (logs in $LOGS):"
	printf '  %s\n' "${failed[@]}" | tee -a "$OUT/rebuild.log"
	if [ $FORCE = 0 ]; then
		log "not copying to /tmp/apkg: the set is incomplete (fix them and re-run, or use --force)"
		exit 1
	fi
fi

mkdir -p /tmp/apkg
cp -v "$PKGS"/*.squashfs /tmp/apkg/ | wc -l | sed 's/$/ packages copied to \/tmp\/apkg/'
log "done: $LANG_NAME $VER and its modules for $ARCH are in /tmp/apkg"
