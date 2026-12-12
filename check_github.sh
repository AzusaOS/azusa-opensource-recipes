#!/bin/bash
# Check GitHub-hosted packages for new upstream releases.
#
# For each package, the newest recipe's first github.com/<owner>/<repo> download URL
# is checked against the repo's latest release (or its tags if it has no releases).
#
# Usage:
#   ./check_github.sh                 # check every package
#   ./check_github.sh dev-libs/ x/y   # only these categories / packages
#   ./check_github.sh -a              # also print up-to-date and unresolved packages
#   ./check_github.sh -j 16           # parallel API requests (default 8)
#
# Output (stdout), one line per outdated package, in the format runbump-style queues read:
#   cat/pkg <local version> <upstream version>
# Diagnostics go to stderr. Needs an authenticated `gh` (5000 API requests/hour).

set -o pipefail
cd "$(dirname "$0")" || exit 1

ALL=0
JOBS=8
FILTERS=()
while [ $# -gt 0 ]; do
	case "$1" in
		-a) ALL=1 ;;
		-j) JOBS="$2"; shift ;;
		-h|--help) sed -n '2,15p' "$0"; exit 0 ;;
		*) FILTERS+=("${1%/}") ;;
	esac
	shift
done

gh auth status >/dev/null 2>&1 || { echo "gh is not authenticated (gh auth login)" >&2; exit 1; }

# turn a tag into a version: drop everything before the first digit, "_" -> "." when there are no dots
tag2ver() {
	local t="$1" v
	v="$(echo "$t" | sed -E 's/^[^0-9]*//')"
	case "$v" in *.*) ;; *) v="${v//_/.}" ;; esac
	echo "$v"
}

# gh api with retries; returns 1 right away on 404
gh_get() {
	local out err i tmp
	tmp="$(mktemp)"
	for i in 1 2 3 4; do
		if out="$(gh api "$@" 2>"$tmp")"; then
			rm -f "$tmp"
			echo "$out"
			return 0
		fi
		err="$(cat "$tmp")"
		case "$err" in *"Not Found"*|*"HTTP 404"*) rm -f "$tmp"; return 1 ;; esac
		sleep $((i * 5))
	done
	rm -f "$tmp"
	echo "!! gh api $1 failed: $err" >&2
	return 2
}

# prereleases and non-release tags
is_unstable() {
	echo "$1" | grep -qiE '(alpha|beta|rc|pre|dev|snapshot|nightly|test|preview)'
}

check_pkg() {
	local dir="$1" pn f lver url owner repo kind json tag ver assets newest
	pn="${dir#*/}"
	f="$(ls "$dir/$pn"-*.sh 2>/dev/null | sort -V | tail -n1)"
	[ -n "$f" ] || return 0
	lver="${f##*/$pn-}"
	lver="${lver%.sh}"

	url="$(grep -oE 'github\.com/[^/ "]+/[^/ "]+/(releases/download|archive|releases)' "$f" | head -n1)"
	[ -n "$url" ] || return 0
	owner="$(echo "$url" | cut -d/ -f2)"
	repo="$(echo "$url" | cut -d/ -f3)"
	# expand ${PN}, ${PN^} and a plain MY_PN= assignment (only simple variable references are evaluated)
	if [[ "$owner/$repo" == *'$'* ]] && [[ "$owner/$repo" =~ ^[A-Za-z0-9_./{}^,\$-]+$ ]]; then
		local my
		my="$(grep -m1 -E '^MY_PN=["'"'"']?[A-Za-z0-9_.{}^,%#$-]*["'"'"']?$' "$f")"
		owner="$(PN="$pn"; eval "$my" 2>/dev/null; eval "echo \"$owner\"" 2>/dev/null)"
		repo="$(PN="$pn"; eval "$my" 2>/dev/null; eval "echo \"$repo\"" 2>/dev/null)"
	fi
	case "$owner$repo" in
		*'$'*|"$owner"|"$repo") [ $ALL = 1 ] && echo "?? $dir $lver (unresolved: $owner/$repo)" >&2; return 0 ;;
	esac
	kind=archive
	case "$url" in */releases/download) kind=prebuilt ;; esac

	tag=""
	if json="$(gh_get "repos/$owner/$repo/releases/latest")"; then
		tag="$(echo "$json" | grep -m1 -oE '"tag_name": *"[^"]*"' | sed -E 's/.*"([^"]*)"$/\1/')"
		assets="$(echo "$json" | grep -cE '"browser_download_url"')"
		# prebuilt recipes need the release files to be attached already
		if [ "$kind" = prebuilt ] && [ "$assets" = 0 ]; then
			echo "!! $dir: release $tag has no assets yet" >&2
			return 0
		fi
		is_unstable "$tag" && tag=""
	fi
	if [ -z "$tag" ]; then
		tag="$(gh_get "repos/$owner/$repo/tags?per_page=100" --jq '.[].name' \
			| while read -r t; do
				is_unstable "$t" && continue
				v="$(tag2ver "$t")"
				echo "$v" | grep -qE '^[0-9]+([._][0-9]+)*[a-z]?$' && echo "$v $t"
			done | sort -V -k1,1 | tail -n1 | cut -d' ' -f2)"
	fi
	if [ -z "$tag" ]; then
		[ $ALL = 1 ] && echo "?? $dir $lver (no release/tag found on $owner/$repo)" >&2
		return 0
	fi
	ver="$(tag2ver "$tag")"

	# a tag that turned into a bare number while the recipe has dots (gs10081 vs 10.08.1) needs a human
	if [[ "$lver" == *.* ]] && [[ "$ver" != *.* ]] && [ ${#ver} -gt 3 ]; then
		echo "?? $dir $lver (tag $tag, can't map to a version)" >&2
		return 0
	fi

	newest="$(printf '%s\n%s\n' "$lver" "$ver" | sort -V | tail -n1)"
	if [ "$ver" != "$lver" ] && [ "$newest" = "$ver" ]; then
		echo "$dir $lver $ver"
	elif [ $ALL = 1 ]; then
		echo "ok $dir $lver (upstream $ver)" >&2
	fi
}
export -f check_pkg tag2ver is_unstable gh_get
export ALL

list_dirs() {
	local d
	for d in */*/; do
		d="${d%/}"
		case "$d" in common/*|.git/*) continue ;; esac
		if [ ${#FILTERS[@]} -gt 0 ]; then
			local ok=0 x
			for x in "${FILTERS[@]}"; do
				case "$d" in "$x"|"$x"/*) ok=1 ;; esac
			done
			[ $ok = 1 ] || continue
		fi
		echo "$d"
	done
}

list_dirs | xargs -P "$JOBS" -I{} bash -c 'check_pkg "$1"' _ {} | sort
