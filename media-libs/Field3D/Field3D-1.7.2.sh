#!/bin/sh
source "../../common/init.sh"

get "https://github.com/imageworks/Field3D/archive/v${PV}.tar.gz" "${P}.tar.gz"
acheck

cd "${S}"

apatch "$FILESDIR/${P}-Use-PkgConfig-for-IlmBase.patch"

cd "${T}"

# HDF5 >= 1.12 changed H5Oget_info*; boost deprecated timer.hpp
export CPPFLAGS="${CPPFLAGS} -DH5_USE_110_API -DBOOST_TIMER_ENABLE_DEPRECATED"
# boost.thread is no longer pulled in transitively
export LDFLAGS="${LDFLAGS} -lboost_thread -lboost_program_options"

importpkg dev-libs/boost media-libs/openexr dev-libs/imath zlib

docmake -DINSTALL_DOCS=OFF -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON

finalize
