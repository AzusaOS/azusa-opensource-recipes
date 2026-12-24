
# --- end of generated part ---
#
# Locates the module packages of /pkg/main for top-level imports.
#
# The apkg daemon is asked first, with the ioctls of
# https://github.com/AzusaOS/apkgrs/blob/master/docs/ioctl.md: the package
# that provides lib/pythonX.Y/site-packages/<name> (a package directory),
# or <name>.py / <name>.<extension suffix>. Its site-packages directory is
# appended to sys.path, and the normal path finder then imports from it.
# When the daemon can't be reached (an apkg-build VM, an old daemon), or
# knows of no such module, the list generated when this package was built
# (_STATIC) is used instead.

import importlib.abc
import importlib.machinery
import os
import sys

_APKG_IOC_PROVIDES = 1
_APKG_IOC_LIST = 2
_APKG_REPLY_MORE = 1
_APKG_ENTRY_CURRENT = 1
_IOC_SIZE = 16376

# packages that provide a module of the same name but shouldn't be used for it
_SKIP = {
    # only for "dry_attr"; "attr" comes from attrs
    'attr': ('dev-python.attr.',),
}

_SP = 'lib/python%d.%d/site-packages' % sys.version_info[:2]
_PYTAG = '.py%d.%d.%d.' % sys.version_info[:3]


class _Apkg:
    """Minimal client of the apkg daemon's ioctl protocol."""

    def __init__(self):
        self.fd = None
        self.dead = False

    def _mounts(self):
        # on ENOTTY from /pkg/main (an overlay), the daemon is reached
        # through /pkg/.main-ro; build.sh binds the real mount at
        # /.apkg-host/main
        yield '/pkg/main'
        yield '/pkg/.main-ro'
        yield '/.apkg-host/main'
        yield os.path.expanduser('~/pkg/main')

    def _send(self, fd, nr, query, flags=0, after=''):
        import fcntl
        import struct
        req = struct.pack('=II', flags, 0) + b''.join(
            s.encode() + b'\0' for s in (query, after, _PLATFORM))
        buf = bytearray(req.ljust(_IOC_SIZE, b'\0'))
        fcntl.ioctl(fd, (3 << 30) | (_IOC_SIZE << 16) | (ord('a') << 8) | nr, buf, True)
        count, rflags = struct.unpack_from('=II', buf, 0)
        out, o = [], 8
        for _ in range(count):
            length, mode, fsize, l1, l2, l3, eflags = struct.unpack_from('=IIQHHHH', buf, o)
            s = o + 24
            strs = []
            for l in (l1, l2, l3):
                strs.append(buf[s:s + l].decode('utf-8', 'surrogateescape'))
                s += l + 1
            out.append((strs[0], strs[1], eflags))
            o += length
        return out, bool(rflags & _APKG_REPLY_MORE)

    def query(self, nr, query, flags=0, after=''):
        """Entries (path, package, flags) and the more flag; None when no
        daemon answers."""
        import errno
        if self.dead:
            return None
        if self.fd is not None:
            try:
                return self._send(self.fd, nr, query, flags, after)
            except OSError as e:
                if e.errno == errno.ENOENT:
                    return [], False
                if e.errno in (errno.EINVAL, errno.ENXIO, errno.EIO, errno.ERANGE):
                    return None
                os.close(self.fd)
                self.fd = None
        for mount in self._mounts():
            try:
                fd = os.open(mount, os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC)
            except OSError:
                continue
            try:
                res = self._send(fd, nr, query, flags, after)
            except OSError as e:
                if e.errno == errno.ENOENT:
                    res = ([], False)
                else:
                    os.close(fd)
                    continue
            self.fd = fd
            return res
        self.dead = True
        return None


class AzusaModuleFinder(importlib.abc.MetaPathFinder):
    def __init__(self):
        self.modules = _STATIC
        self.apkg = _Apkg()
        self.cache = {}
        self.stdlib = set(sys.builtin_module_names) | set(getattr(sys, 'stdlib_module_names', ()))

    def _providers(self, name):
        """The site-packages directories of the packages that provide `name`,
        from the apkg daemon; None when it can't be asked."""
        res = self.apkg.query(_APKG_IOC_PROVIDES, _SP + '/' + name)
        if res is None:
            return None
        entries = res[0]
        if not entries:
            # a single-file module: name.py, name.cpython-312-x86_64-linux-gnu.so, ...
            res = self.apkg.query(_APKG_IOC_LIST, _SP + '/' + name + '.')
            if res is None:
                return None
            suffixes = tuple(importlib.machinery.all_suffixes())
            entries = [e for e in res[0] if e[0][len(_SP) + 1 + len(name):] in suffixes]
        skip = _SKIP.get(name, ())
        pkgs = [e for e in entries if e[1] and not e[1].startswith(skip)]
        # the modules built for this very python; else those of another
        # X.Y.z, current versions first (same ABI, as the path says)
        exact = [e for e in pkgs if _PYTAG in e[1]]
        if exact:
            pkgs = exact
        else:
            pkgs.sort(key=lambda e: not e[2] & _APKG_ENTRY_CURRENT)
        dirs = []
        for e in pkgs:
            d = '/pkg/main/' + e[1] + '/' + _SP
            if d not in dirs:
                dirs.append(d)
        return dirs

    def _lookup(self, name):
        if name in self.cache:
            return self.cache[name]
        dirs = self._providers(name)
        if not dirs:
            dirs = self.modules.get(name, [])
        self.cache[name] = dirs
        return dirs

    def find_spec(self, fullname, path=None, target=None):
        """Add the directories of the packages that provide `fullname` to
        sys.path, for the path finder."""
        if fullname == 'distutils':
            finder = __import__('_distutils_hack').DistutilsMetaFinder()
            return finder.spec_for_distutils()
        if path is not None or '.' in fullname or fullname in self.stdlib:
            # submodules are found through their package's __path__
            return None
        for module_path in self._lookup(fullname):
            if module_path not in sys.path:
                sys.path.append(module_path)
        return None


sys.meta_path.insert(0, AzusaModuleFinder())
