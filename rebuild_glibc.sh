#!/bin/bash
# Rebuild glibc with apkg-build, in two passes:
#   1. a plain build: the recipe can only generate the locales when glibc
#      itself is installed (/pkg/main/sys-libs.glibc.core.<version>), so this
#      one has none
#   2. the same build again, with pass 1 loaded through --unsigned: now with
#      locales (sys-libs.glibc.data.locale and its locale-archive)
#
# Usage: ./rebuild_glibc.sh [--arch ARCH] [-V VERSION]
#   --arch  amd64 (default), 386 or arm64
#   -V      the glibc version (default: the newest recipe)
#   APKG_BUILD in the environment: the apkg-build binary to use
#
# The packages go to ~/.cache/apkg-build/rebuild/glibc-<version>.<arch>/{pass1,final},
# and the final ones to /tmp/apkg, once the locale archive is checked.

set -o pipefail
cd "$(dirname "$0")" || exit 1

B="${APKG_BUILD:-/pkg/main/azusa.apkg-build.core.linux.amd64/bin/apkg-build}"
ARCH=amd64
VER=""
while [ $# -gt 0 ]; do
	case "$1" in
		--arch) ARCH="$2"; shift ;;
		-V) VER="$2"; shift ;;
		-h|--help) sed -n '2,15p' "$0"; exit 0 ;;
		*) echo "unknown option $1" >&2; exit 1 ;;
	esac
	shift
done
[ -n "$VER" ] || VER="$(ls sys-libs/glibc/glibc-*.sh | sed 's/.*glibc-\(.*\)\.sh$/\1/' | sort -V | tail -n1)"
[ -f "sys-libs/glibc/glibc-$VER.sh" ] || { echo "no recipe sys-libs/glibc/glibc-$VER.sh" >&2; exit 1; }

OUT="$HOME/.cache/apkg-build/rebuild/glibc-$VER.$ARCH"
mkdir -p "$OUT/pass1" "$OUT/final" "$OUT/logs"
log() { echo "$(date '+%F %T') $*" | tee -a "$OUT/rebuild.log"; }

if ls "$OUT/pass1"/sys-libs.glibc.core.*.squashfs >/dev/null 2>&1; then
	log "pass 1 already built, reusing it"
else
	log "pass 1: glibc $VER for $ARCH"
	"$B" build --arch "$ARCH" -V "$VER" --out-dir "$OUT/pass1" sys-libs/glibc </dev/null >"$OUT/logs/pass1.log" 2>&1 \
		|| { log "FAILED: pass 1 (see $OUT/logs/pass1.log)"; exit 1; }
fi

log "pass 2: glibc $VER for $ARCH, with pass 1 installed"
rm -f "$OUT/final"/*.squashfs
"$B" build --arch "$ARCH" -V "$VER" --out-dir "$OUT/final" --unsigned "$OUT/pass1" sys-libs/glibc </dev/null >"$OUT/logs/pass2.log" 2>&1 \
	|| { log "FAILED: pass 2 (see $OUT/logs/pass2.log)"; exit 1; }

# the locales are the point of pass 2
LOC="$(ls "$OUT/final"/sys-libs.glibc.data.locale.*.squashfs 2>/dev/null | head -n1)"
if [ -z "$LOC" ] || ! unsquashfs -l "$LOC" | grep -q '/locale-archive$'; then
	log "FAILED: pass 2 has no locale-archive (see $OUT/logs/pass2.log)"
	exit 1
fi

mkdir -p /tmp/apkg
cp -v "$OUT/final"/*.squashfs /tmp/apkg/ | wc -l | sed 's/$/ packages copied to \/tmp\/apkg/'
log "done: glibc $VER for $ARCH (with locales) is in /tmp/apkg"
