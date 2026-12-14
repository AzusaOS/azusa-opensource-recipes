#!/bin/sh
source "../../common/init.sh"

get https://ftp.gnu.org/gnu/pth/${P}.tar.gz
acheck

cd "${T}"

# the sigstack probe runs a test program that hangs on current glibc (sigstack
# is obsolete), and pth's setjmp method has no case for current glibc
# ("Unsupported Linux (g)libc version"): use makecontext/swapcontext
doconflight --disable-static \
	--with-mctx-mth=mcsc --with-mctx-dsp=sc --with-mctx-stk=mc \
	ac_cv_func_sigstack=no

make
make install DESTDIR="${D}"

finalize
