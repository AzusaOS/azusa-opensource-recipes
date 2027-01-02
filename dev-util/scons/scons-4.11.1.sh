#!/bin/sh
source ../../common/init.sh
inherit python

pythondownload "$PN" "$PV"
acheck

cd "${S}"

# pyproject.toml uses the PEP 639 license fields, which need setuptools 77: go
# back to the older table form our setuptools validates
sed -i -e 's/^license = "MIT".*$/license = { text = "MIT" }/' -e '/^license-files = \[/,/^\]/d' pyproject.toml || die
grep -q '^license = { text = "MIT" }$' pyproject.toml || die "pyproject.toml: license not rewritten"

pythonsetup
archive
