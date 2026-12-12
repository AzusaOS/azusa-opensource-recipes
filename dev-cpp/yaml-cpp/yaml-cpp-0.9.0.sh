#!/bin/sh
source "../../common/init.sh"

get https://github.com/jbeder/yaml-cpp/archive/refs/tags/${P}.tar.gz
acheck

cd "${T}"

# tools: util/parse util/read util/sandbox

docmake -DYAML_BUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TOOLS=OFF -DYAML_CPP_BUILD_TESTS=OFF

finalize
