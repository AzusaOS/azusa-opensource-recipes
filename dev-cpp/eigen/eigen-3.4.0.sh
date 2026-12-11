#!/bin/sh
source "../../common/init.sh"

get https://gitlab.com/lib${PN}/${PN}/-/archive/${PV}/${P}.tar.gz
acheck

cd "${T}"

importpkg dev-libs/boost dev-util/nvidia-cuda-toolkit:11.7 sci-libs/suitesparse

OPTS=(
	-DCHOLMOD_INCLUDES="/pkg/main/sci-libs.suitesparse.dev.${OS}.${ARCH}/include/suitesparse"
	-DCHOLMOD_LIBRARIES="/pkg/main/sci-libs.suitesparse.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	-DUMFPACK_INCLUDES="/pkg/main/sci-libs.suitesparse.dev.${OS}.${ARCH}/include/suitesparse"
	-DUMFPACK_LIBRARIES="/pkg/main/sci-libs.suitesparse.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	-DKLU_INCLUDES="/pkg/main/sci-libs.suitesparse.dev.${OS}.${ARCH}/include/suitesparse"
	-DKLU_LIBRARIES="/pkg/main/sci-libs.suitesparse.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	-DSPQR_INCLUDES="/pkg/main/sci-libs.suitesparse.dev.${OS}.${ARCH}/include/suitesparse"
	-DSPQR_LIBRARIES="/pkg/main/sci-libs.suitesparse.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	-DSUPERLU_INCLUDES="/pkg/main/sci-libs.superlu.dev.${OS}.${ARCH}/include"
	-DSUPERLU_LIBRARIES="/pkg/main/sci-libs.superlu.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	-DMPFR_INCLUDES="/pkg/main/dev-libs.mpfr.dev.${OS}.${ARCH}/include"
	-DMPFR_LIBRARIES="/pkg/main/dev-libs.mpfr.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	-DGMP_INCLUDES="/pkg/main/dev-libs.gmp.dev.${OS}.${ARCH}/include"
	-DGMP_LIBRARIES="/pkg/main/dev-libs.gmp.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	-DADOLC_INCLUDES="/pkg/main/sci-libs.adolc.dev.${OS}.${ARCH}/include"
	-DADOLC_LIBRARIES="/pkg/main/sci-libs.adolc.libs.${OS}.${ARCH}/lib$LIB_SUFFIX"

	# GOOGLEHASH_INCLUDES GOOGLEHASH_COMPILE

	-DEIGEN_TEST_NO_OPENGL=ON
	-DEIGEN_TEST_CXX11=ON
	-DEIGEN_TEST_NOQT=ON
	-DEIGEN_TEST_ALTIVEC=ON
	-DEIGEN_TEST_CUDA=ON
	-DEIGEN_TEST_OPENMP=OFF
	-DEIGEN_TEST_NEON64=ON
	-DEIGEN_TEST_VSX=ON
)

docmake "${OPTS[@]}"

finalize
