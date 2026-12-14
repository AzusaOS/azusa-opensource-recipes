# AzusaOS package recipes

Scripts and patches used to build apkg files for various pieces of software.

We start from the ground up, with stuff requiring the less dependencies.

## Maintaining bootstrap recipes

The standalone [apkg-build bootstrap](https://github.com/AzusaOS/apkg-build/blob/master/bootstrap/README.md#refreshing-from-apkg-recipes)
reads versions and sources from the TOML recipes in this repository.
See [zlib](sys-libs/zlib/build.toml) for a single archive and
[Bash](app-shells/bash/build.toml) for an archive with numbered patches.

* List supported versions under `[versions]`. Bootstrap selects `stable`
  when set, otherwise the greatest listed version.
* In the first matching `[[build]]` rule, list each HTTPS archive and patch
  in `source`. Use `URL -> filename` for a local rename. The bootstrap
  generator reads this list without running any shell hooks.
* Record each local filename, byte count and SHA-256 in `metadata.toml`.
  To refresh one release, run the following from this checkout with a
  current build of `apkg-build`. Review the downloaded files and digests
  against upstream before committing the recipe and metadata together.

```sh
export APKG_RECIPES="$PWD"
apkg-build plan -V 1.4 sys-libs/zlib
apkg-build refresh-hashes -V 1.4 sys-libs/zlib
git diff -- sys-libs/zlib
```

Run `apkg-build bootstrap freeze --check` to compare the checkout with
the snapshot embedded in the binary. Changes take effect in a standalone
run after refreshing its manifest in the builder project or passing a
newly generated file with `--manifest`.

## Running apkg

	curl -s https://raw.githubusercontent.com/TrisTech/make-go/master/get.sh | /bin/sh -s apkg
	./apkg

## Requesting an update

If a given package has an update released by its developer and it has not been
ported here, please [open an issue](https://github.com/AzusaOS/azusa-opensource-recipes/issues/new)
and specify the package name, released version number and any relevant information.

The same applies for missing packages.

# Standard package naming

Currently package names mimic names found in Gentoo's portage, with some
small differences. The build system has also some similarities, including
variable names/etc.

All programs are installed in /pkg/main, using a name under the form of:

	category.name.subcategory.version

Subcategories can be one of:

* __core__: this is the main package, includes binaries, support files, etc
* __libs__: linkable libraries provided by the package
* __dev__: development files, such as static libraries, headers, cmake files, etc
* __doc__: documentation, such as man pages, etc
* __mod__: module files to be used in other contexts, such as python/etc
* __fonts__: for font files to be indexed
* __sgml__: for DTD/etc to be indexed
* __src__: source files for a given packages, not needed except for compiling (headers should be in dev)
* __misc__: other files such as reference art, generally not needed to run a package

Typically a file can be adressed without specifying a version. For example it
is possible to run Python with the following line:

	/pkg/main/dev-lang.python.core/bin/python3

If however a specific version is needed, access to the latest python2 can be
done this way:

	/pkg/main/dev-lang.python.core.2/bin/python

Note that the special package azusa.symlinks offers a number of symlinks to the
different existing packages, allowing access to latest version of most packages.

# TODO

* Improve packages instruction syntax
* Call tests prior to archive
* Run checksum and/or signature check on downloaded files
