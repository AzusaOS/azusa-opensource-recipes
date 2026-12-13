#!/bin/bash
# Prepare a rootless build sandbox.
#
# The actual namespace + mount setup (user/pid/mount namespaces, a writable
# overlay on /pkg/main, a fresh /dev and /proc) is performed by bubblewrap when
# run_in_sandbox launches a command. Because everything happens inside a user
# namespace this no longer requires root, and every mount is torn down
# automatically when the sandboxed process exits (nothing leaks into the host).

set -e

source "common/arch.sh"

BWRAP="/pkg/main/sys-apps.bubblewrap.core.linux.${ARCH}/bin/bwrap"
# bwrap runs on the host: when building for another arch (e.g. setarch i686 for
# 386) without a bwrap of that arch, use the host's 64-bit one
if [ ! -x "$BWRAP" ]; then
	for foo in amd64 arm64; do
		if [ -x "/pkg/main/sys-apps.bubblewrap.core.linux.$foo/bin/bwrap" ]; then
			BWRAP="/pkg/main/sys-apps.bubblewrap.core.linux.$foo/bin/bwrap"
			break
		fi
	done
fi
if [ ! -x "$BWRAP" ]; then
	echo "bubblewrap not found at $BWRAP"
	echo "Build it first: ./build.sh sys-apps/bubblewrap"
	exit 1
fi

# Rootless builds map the invoking user's subordinate uid/gid ranges into the
# sandbox (see run_in_sandbox), which is what lets the build chown files to
# arbitrary owners. Check the prerequisites up front so a misconfigured host
# fails here with a clear message instead of deep inside a build.
check_rootless_prereqs() {
	local user uid h f missing

	# real root already has every privilege needed; no id mapping involved
	[ "$(id -u)" -eq 0 ] && return 0

	for h in newuidmap newgidmap; do
		if ! command -v "$h" >/dev/null 2>&1; then
			echo "ERROR: $h not found; rootless id mapping needs it (package: shadow)."
			exit 1
		fi
	done

	user="$(id -un)"
	uid="$(id -u)"
	for f in /etc/subuid /etc/subgid; do
		if [ ! -e "$f" ] || ! grep -qE "^($user|$uid):[0-9]+:[0-9]+" "$f"; then
			missing="$missing $f"
		fi
	done
	if [ -n "$missing" ]; then
		echo "ERROR: no subordinate uid/gid range for '$user' (missing/empty entry in:$missing)"
		echo
		echo "Rootless builds need a subuid/subgid range for your user. Configure it"
		echo "once (as root), then re-run the build:"
		echo "    usermod --add-subuids 100000-165535 --add-subgids 100000-165535 $user"
		echo "  or append manually:"
		echo "    echo '$user:100000:65536' >> /etc/subuid"
		echo "    echo '$user:100000:65536' >> /etc/subgid"
		exit 1
	fi
}
check_rootless_prereqs

# Unprivileged users get a range-mapped user namespace (see run_in_sandbox);
# real root runs bwrap directly in the initial namespace.
if [ "$(id -u)" -eq 0 ]; then
	USERNS_CMD=()
else
	USERNS_CMD=(unshare --user --map-auto --map-root-user --setgroups allow)
fi

tmp_dir=$(mktemp -d -t azusa-XXXXXXXXXX)
chmod 0755 "$tmp_dir"

unset LC_ALL LANG TMPDIR
# host toolchain settings must not leak into the build (eg. Gentoo java-config,
# /opt/cuda pkgconfig, GOPATH)
unset JAVA_HOME JDK_HOME JAVAC JAVACC CLASSPATH JAVA_TOOL_OPTIONS ANT_HOME MAVEN_HOME GRADLE_HOME \
	CC CXX CPP CFLAGS CXXFLAGS CPPFLAGS LDFLAGS FCFLAGS PKG_CONFIG_PATH PKG_CONFIG_LIBDIR \
	GOPATH GOROOT GOFLAGS CARGO_HOME RUSTUP_HOME RUSTFLAGS PYTHONPATH PYTHONHOME PERL5LIB
export LC_ALL=C.utf8

echo "Temporary environment is in $tmp_dir ARCH=$ARCH"

# build the base FHS tree (bin/lib symlinks into /pkg/main, /etc from
# baselayout, apkg binaries, ...). The /dev nodes it can only mknod as root are
# skipped here; bubblewrap's --dev provides them instead.
"/pkg/main/azusa.symlinks.core.linux.${ARCH}/azusa/makeroot.sh" "$tmp_dir"

# mountpoints filled in by bubblewrap at launch
mkdir -p "$tmp_dir/pkg/main" "$tmp_dir/build" "$tmp_dir/run" \
	"$tmp_dir/.pkg-main-rw" "$tmp_dir/.pkg-main-work"

# host directory that receives the built .squashfs packages
APKG_OUT="${APKG_OUT:-/tmp/apkg}"

# The sandbox writes packages to a staging dir private to this build (bound at
# /tmp/apkg inside), and publish_staged moves them to $APKG_OUT afterwards.
# Publishing/syncing deletes $APKG_OUT; binding it directly meant a sync during a
# build left the sandbox pointing at a deleted directory and mksquashfs failed.
APKG_STAGE="$tmp_dir/.apkg-stage"
mkdir -p "$APKG_STAGE"

# publish_staged: move packages built in this sandbox to $APKG_OUT
publish_staged() {
	local f
	for f in "$APKG_STAGE"/*; do
		[ -e "$f" ] || continue
		mkdir -p "$APKG_OUT"
		mv -f "$f" "$APKG_OUT"/
		echo "Output: $APKG_OUT/$(basename "$f")"
	done
}

cleanuptmp() {
	echo "Cleaning up $tmp_dir"
	# The build may have created files owned by mapped subuids (e.g. source
	# extracted with its archived ownership), which the invoking user cannot
	# remove directly. Delete from inside a range-mapped user namespace, where
	# in-namespace root can unlink them; fall back to a plain rm otherwise.
	"${USERNS_CMD[@]}" rm -fr "$tmp_dir" 2>/dev/null || rm -fr "$tmp_dir" 2>/dev/null || true
}
trap cleanuptmp EXIT

# run_in_sandbox <command...>
# Launch a command inside the build sandbox. Extra bwrap options (e.g. --chdir)
# may be passed before the command.
#
# The user namespace is created by unshare (not bwrap) with --map-auto, which
# maps the invoking user to in-namespace root (uid 0) *and* the /etc/subuid
# range to in-namespace uids 1..N. That range is what lets the build chown files
# to arbitrary owners (needed by some packages) - something bwrap's own
# --unshare-user, which only maps a single uid, cannot do. bwrap then reuses
# this namespace (no --unshare-user) to set up the overlay, /dev, /proc, etc.
#
# Because in-namespace root maps back to the invoking user, packages written to
# /tmp/apkg (the staging dir) come back owned by that user, so no post-build
# chown is needed.
# Requires /etc/subuid + /etc/subgid entries for the invoking user. When invoked
# as real root, the namespace step is skipped (USERNS_CMD is empty) and bwrap
# runs with root's own privileges.
# /pkg/main is overlaid in the sandbox, which hides the apkg daemon's ioctls:
# the real mount is also bound read-only at /.apkg-host/main, for
# apkg-ctl -base /.apkg-host (azusa/symlinks)
run_in_sandbox() {
	"${USERNS_CMD[@]}" "$BWRAP" \
		--unshare-pid --unshare-ipc --unshare-uts --die-with-parent \
		--setenv HOME /root \
		--bind "$tmp_dir" / \
		--overlay-src /pkg/main \
		--overlay "$tmp_dir/.pkg-main-rw" "$tmp_dir/.pkg-main-work" /pkg/main \
		--bind "$tmp_dir/.pkg-main-rw" /.pkg-main-rw \
		--ro-bind /pkg/main /.apkg-host/main \
		--dev /dev --proc /proc \
		--tmpfs /tmp --bind "$APKG_STAGE" /tmp/apkg \
		"$@"
}
