#!/bin/sh
source "../../common/init.sh"

get https://github.com/wdas/${PN}/archive/v${PV}.tar.gz "${P}.tar.gz"
acheck

# gtest requires C++17 but CMakeLists.txt hardcodes 11
sed -i 's/SET(CMAKE_CXX_STANDARD 11)/SET(CMAKE_CXX_STANDARD 17)/' "${S}"/CMakeLists.txt
# std::ios::streampos is gone in C++17
sed -i 's/std::ios::streampos/std::streampos/g; s/std::ios::streamoff/std::streamoff/g' "${S}"/src/lib/io/ZIP.cpp

cd "${T}"

importpkg gl glu glut zlib dev-cpp/gtest media-libs/freeglut media-libs/libglvnd media-libs/glu

# partio links ${GLUT_LIBRARY}, which current FindGLUT no longer sets
docmake -DGLUT_LIBRARY=/pkg/main/media-libs.freeglut.libs.${OS}.${ARCH}/lib$LIB_SUFFIX/libglut.so

finalize
