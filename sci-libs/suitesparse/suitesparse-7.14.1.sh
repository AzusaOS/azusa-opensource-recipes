#!/bin/sh
source "../../common/init.sh"

get https://github.com/DrTimothyAldenDavis/SuiteSparse/archive/refs/tags/v${PV}.tar.gz ${P}.tar.gz
acheck

cd "${T}"

importpkg sci-libs/openblas

# GraphBLAS/LAGraph (huge, unused) and SPEX (gmp/mpfr) left out
docmake \
	-DSUITESPARSE_ENABLE_PROJECTS="suitesparse_config;mongoose;amd;btf;camd;ccolamd;colamd;cholmod;cxsparse;ldl;klu;umfpack;paru;rbio;spqr" \
	-DSUITESPARSE_USE_CUDA=OFF \
	-DSUITESPARSE_USE_FORTRAN=OFF \
	-DSUITESPARSE_DEMOS=OFF \
	-DBUILD_TESTING=OFF \
	-DBUILD_STATIC_LIBS=OFF \
	-DBLA_VENDOR=OpenBLAS

finalize
