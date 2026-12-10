# make sure we run in virtual env
if [ -d /.pkg-main-rw ]; then
	# make asciidoc work
	ln -snfT /pkg/main/app-text.asciidoc.core.${OS}.${ARCH}/etc/asciidoc /etc/asciidoc
fi
