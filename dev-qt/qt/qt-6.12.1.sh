#!/bin/bash
source "../../common/init.sh"

# Qt 6, built in one run from the per-module tarballs, and split into one set of
# packages per module (dev-qt.<module>.{core,libs,dev,doc}), so that users only
# download the modules they actually use.
#
# Layout of each module (Qt needs all its install dirs under a single prefix):
#  - dev:  the install prefix. Physically holds include/, lib64/cmake,
#          lib64/pkgconfig, lib64/qt6/{mkspecs,modules,metatypes} and the
#          libQt6*.so dev links; everything else is a symlink into libs/core,
#          so cmake/qmake consumers see a complete prefix.
#  - libs: the runtime prefix. Holds lib64/libQt6*.so.* and lib64/qt6/{plugins,qml}.
#          QtCore is relocatable and computes its prefix from where libQt6Core.so
#          was loaded (ld.so.cache -> qtbase libs), and rpath is disabled so it
#          never gets loaded through the dev package.
#  - core: bin/, libexec/ and share/qt6 (data, translations).
#  - doc:  share/doc.
#
# Plugins/QML/translations of the other modules are found at runtime through a
# qt.conf shipped in qtbase libs (read by QtCore when the application has no
# qt.conf of its own), listing the dirs of every module built here. The qtbase
# Qt6Config.cmake likewise knows the dev prefix of every module, so
# find_package(Qt6 COMPONENTS ...) works with only qtbase dev in CMAKE_PREFIX_PATH.
#
# QtWebEngine is built separately (dev-qt/qtwebengine).

# build order matters: dependencies first
QT_MODULES=(
	qtbase
	qtshadertools
	qtsvg
	qtimageformats
	qtlanguageserver
	qtdeclarative
	qttools
	qttranslations
	qt5compat
	qtwayland
	qtwebsockets
	qtwebchannel
	qthttpserver
	qtserialport
	qtserialbus
	qtsensors
	qtpositioning
	qtlocation
	qtmultimedia
	qtspeech
	qtconnectivity
	qtnetworkauth
	qtremoteobjects
	qtscxml
	qtcharts
	qtdatavis3d
	qtquick3d
	qtquick3dphysics
	qtgraphs
	qtquicktimeline
	qtlottie
	qtvirtualkeyboard
	qtgrpc
	qt3d
)

for mod in "${QT_MODULES[@]}"; do
	download "https://download.qt.io/official_releases/qt/${PV%.*}/${PV}/submodules/${mod}-everywhere-src-${PV}.tar.xz"
done
acheck

importpkg zlib app-arch/zstd app-arch/brotli media-libs/libpng media-libs/libjpeg-turbo \
	media-libs/freetype media-libs/fontconfig media-libs/harfbuzz dev-libs/libpcre2 dev-libs/icu \
	dev-libs/openssl sys-apps/dbus dev-libs/glib dev-libs/double-conversion dev-db/sqlite \
	x11-libs/libxkbcommon x11-libs/libxcb x11-libs/xcb-util x11-libs/xcb-util-cursor \
	x11-libs/xcb-util-image x11-libs/xcb-util-keysyms x11-libs/xcb-util-renderutil \
	x11-libs/xcb-util-wm x11-libs/libX11 x11-libs/libXext x11-libs/libXrender x11-libs/libXi \
	x11-libs/libSM x11-libs/libICE media-libs/mesa media-libs/libglvnd x11-libs/libdrm dev-libs/wayland \
	dev-libs/libinput dev-libs/libevdev sys-fs/eudev dev-util/vulkan-headers net-print/cups \
	app-crypt/mit-krb5 media-libs/libwebp media-libs/tiff media-libs/assimp \
	media-video/ffmpeg media-libs/alsa-lib media-sound/pulseaudio media-libs/gstreamer \
	app-accessibility/at-spi2-core dev-libs/protobuf app-text/hunspell

LIBDIR="lib$LIB_SUFFIX"

# where each piece of a module ends up
qt_dev() { echo "/pkg/main/dev-qt.$1.dev.${PVRF}"; }
qt_libs() { echo "/pkg/main/dev-qt.$1.libs.${PVRF}"; }
qt_core() { echo "/pkg/main/dev-qt.$1.core.${PVRF}"; }
qt_doc() { echo "/pkg/main/dev-qt.$1.doc.${PVRF}"; }

QTCONF="$(qt_libs qtbase)/${LIBDIR}/qt6/qt.conf"

cd "${WORKDIR}"
for mod in "${QT_MODULES[@]}"; do
	tar xf "${mod}-everywhere-src-${PV}.tar.xz"
done

# qtbase: fall back to the qt.conf in qtbase libs when the application has none
sed -i -e '/^    return nullptr;     \/\/no luck$/i\
    qtconfig = QStringLiteral("'"${QTCONF}"'");\
    if (QFile::exists(qtconfig))\
        return std::make_unique<QSettings>(qtconfig, QSettings::IniFormat);' \
	"qtbase-everywhere-src-${PV}/src/corelib/global/qlibraryinfo.cpp"
grep -q "${QTCONF}" "qtbase-everywhere-src-${PV}/src/corelib/global/qlibraryinfo.cpp" || die "qt.conf fallback patch failed"

QT_FAILED=()
QT_BUILT=()
QT_PREFIXES=""

for mod in "${QT_MODULES[@]}"; do
	echo "=== Building ${mod} ==="
	mkdir -p "${T}/${mod}"
	cd "${T}/${mod}"

	CMAKE_OPTS=(
		-S "${WORKDIR}/${mod}-everywhere-src-${PV}" -B .
		-G Ninja -Wno-dev
		-DCMAKE_BUILD_TYPE=Release
		-DCMAKE_INSTALL_PREFIX="$(qt_dev "$mod")"
		-DCMAKE_SYSTEM_INCLUDE_PATH="${CMAKE_SYSTEM_INCLUDE_PATH}"
		-DCMAKE_SYSTEM_LIBRARY_PATH="${CMAKE_SYSTEM_LIBRARY_PATH}"
		-DCMAKE_C_FLAGS="${CPPFLAGS} -O2"
		-DCMAKE_CXX_FLAGS="${CPPFLAGS} -O2"
		-DQT_BUILD_EXAMPLES=OFF
		-DQT_BUILD_TESTS=OFF
		-DQT_GENERATE_SBOM=OFF
	)
	if [ "$mod" = qtbase ]; then
		CMAKE_OPTS+=(
			-DINSTALL_LIBDIR="${LIBDIR}"
			-DINSTALL_ARCHDATADIR="${LIBDIR}/qt6"
			-DINSTALL_PLUGINSDIR="${LIBDIR}/qt6/plugins"
			-DINSTALL_QMLDIR="${LIBDIR}/qt6/qml"
			-DINSTALL_MKSPECSDIR="${LIBDIR}/qt6/mkspecs"
			-DINSTALL_DESCRIPTIONSDIR="${LIBDIR}/qt6/modules"
			-DINSTALL_LIBEXECDIR=libexec
			-DINSTALL_DATADIR=share/qt6
			-DINSTALL_TRANSLATIONSDIR=share/qt6/translations
			-DINSTALL_DOCDIR=share/doc/qt6
			-DINSTALL_EXAMPLESDIR=share/qt6/examples
			-DFEATURE_relocatable=ON
			-DFEATURE_rpath=OFF
			-DFEATURE_system_zlib=ON
			-DFEATURE_system_png=ON
			-DFEATURE_system_jpeg=ON
			-DFEATURE_system_freetype=ON
			-DFEATURE_system_harfbuzz=ON
			-DFEATURE_system_pcre2=ON
			-DFEATURE_system_doubleconversion=ON
			-DFEATURE_system_sqlite=ON
			-DFEATURE_openssl_linked=ON
			-DFEATURE_dbus_linked=ON
			-DFEATURE_icu=ON
			-DFEATURE_glib=ON
			-DFEATURE_xcb=ON
			-DFEATURE_wayland=ON
			-DFEATURE_libinput=ON
			-DFEATURE_libudev=ON
			-DFEATURE_cups=ON
			-DFEATURE_vulkan=ON
			-DFEATURE_gtk3=OFF
			-DFEATURE_sql_mysql=OFF
			-DFEATURE_sql_psql=OFF
			-DFEATURE_sql_odbc=OFF
		)
	else
		# find qtbase and the modules built so far
		CMAKE_OPTS+=(-DCMAKE_PREFIX_PATH="$(qt_dev qtbase)${QT_PREFIXES:+;${QT_PREFIXES//:/;}}")
		export QT_ADDITIONAL_PACKAGES_PREFIX_PATH="${QT_PREFIXES}"
	fi

	if cmake "${CMAKE_OPTS[@]}" && ninja -j"$NPROC" && ninja install; then
		QT_BUILT+=("$mod")
		QT_PREFIXES="${QT_PREFIXES:+${QT_PREFIXES}:}$(qt_dev "$mod")"
		# no rpath: Qt tools run by the following modules (moc, qmlcachegen, ...)
		# need to find the libraries built so far
		export LD_LIBRARY_PATH="$(qt_dev "$mod")/${LIBDIR}${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
	else
		echo "!!! ${mod} FAILED"
		if [ "$mod" = qtbase ]; then
			die "qtbase failed to build"
		fi
		QT_FAILED+=("$mod")
	fi
done
unset QT_ADDITIONAL_PACKAGES_PREFIX_PATH LD_LIBRARY_PATH

echo "Built: ${QT_BUILT[*]}"
echo "Failed: ${QT_FAILED[*]}"

# move installed modules from the overlay to ${D}
mkdir -p "${D}/pkg/main"
for mod in "${QT_BUILT[@]}"; do
	mv -T "/.pkg-main-rw/dev-qt.${mod}.dev.${PVRF}" "${D}$(qt_dev "$mod")"
done

# move $1 (path relative to the module prefix) from dev to the $2 package,
# leaving a symlink in dev
qt_move() {
	local mod="$1" rel="$2" dst="$3"
	local src="${D}$(qt_dev "$mod")/$rel"
	if [ ! -e "$src" ] && [ ! -L "$src" ]; then
		return
	fi
	mkdir -p "$(dirname "${D}${dst}/$rel")"
	mv -T "$src" "${D}${dst}/$rel"
	ln -snf "${dst}/$rel" "$src"
}

QT_PLUGIN_DIRS=()
QT_QML_DIRS=()
QT_TR_DIRS=()

for mod in "${QT_BUILT[@]}"; do
	dev="$(qt_dev "$mod")"
	libs="$(qt_libs "$mod")"
	core="$(qt_core "$mod")"

	# runtime libraries: the real files and the soname links, not the .so dev links
	for so in "${D}${dev}/${LIBDIR}"/lib*.so.*; do
		[ -e "$so" ] || [ -L "$so" ] || continue
		qt_move "$mod" "${LIBDIR}/$(basename "$so")" "$libs"
	done
	qt_move "$mod" "${LIBDIR}/qt6/plugins" "$libs"
	qt_move "$mod" "${LIBDIR}/qt6/qml" "$libs"

	qt_move "$mod" bin "$core"
	qt_move "$mod" libexec "$core"
	qt_move "$mod" share/doc "$(qt_doc "$mod")"
	qt_move "$mod" share/qt6 "$core"
	rmdir "${D}${dev}/share" 2>/dev/null || true

	[ -d "${D}${libs}/${LIBDIR}/qt6/plugins" ] && QT_PLUGIN_DIRS+=("${libs}/${LIBDIR}/qt6/plugins")
	[ -d "${D}${libs}/${LIBDIR}/qt6/qml" ] && QT_QML_DIRS+=("${libs}/${LIBDIR}/qt6/qml")
	[ -d "${D}${core}/share/qt6/translations" ] && QT_TR_DIRS+=("${core}/share/qt6/translations")
done

# qtbase libs is the runtime prefix: give it a full view of the qtbase install
# (symlinks are only followed, and the target packages only fetched, when used)
qbase_libs="$(qt_libs qtbase)"
qbase_dev="$(qt_dev qtbase)"
for rel in bin libexec include share "${LIBDIR}/qt6/mkspecs" "${LIBDIR}/qt6/modules" "${LIBDIR}/qt6/metatypes"; do
	if [ -e "${D}${qbase_dev}/$rel" ] || [ -L "${D}${qbase_dev}/$rel" ]; then
		if [ ! -e "${D}${qbase_libs}/$rel" ] && [ ! -L "${D}${qbase_libs}/$rel" ]; then
			mkdir -p "$(dirname "${D}${qbase_libs}/$rel")"
			ln -snf "${qbase_dev}/$rel" "${D}${qbase_libs}/$rel"
		fi
	fi
done

# qt.conf with the dirs of all the modules, qtbase's own first so that the
# single-path QLibraryInfo::path() keeps reporting qtbase's
qt_join() { local IFS=,; echo "$*"; }
mkdir -p "$(dirname "${D}${QTCONF}")"
cat >"${D}${QTCONF}" <<EOF
[Config]
MergeQtConf=true

[Paths]
Plugins=$(qt_join "${QT_PLUGIN_DIRS[@]}")
QmlImports=$(qt_join "${QT_QML_DIRS[@]}")
EOF
if [ ${#QT_TR_DIRS[@]} -gt 0 ]; then
	echo "Translations=$(qt_join "${QT_TR_DIRS[@]}")" >>"${D}${QTCONF}"
fi
cat "${D}${QTCONF}"

# Qt6Config.cmake: default the additional prefixes to all the module dev packages
qt_cmake_prefixes=""
for mod in "${QT_BUILT[@]}"; do
	[ "$mod" = qtbase ] && continue
	qt_cmake_prefixes="${qt_cmake_prefixes:+${qt_cmake_prefixes};}$(qt_dev "$mod")"
done
sed -i \
	-e 's|^set(QT_ADDITIONAL_PACKAGES_PREFIX_PATH "" CACHE STRING|set(QT_ADDITIONAL_PACKAGES_PREFIX_PATH "'"${qt_cmake_prefixes}"'" CACHE STRING|' \
	-e 's|^set(QT_ADDITIONAL_HOST_PACKAGES_PREFIX_PATH "" CACHE STRING|set(QT_ADDITIONAL_HOST_PACKAGES_PREFIX_PATH "'"${qt_cmake_prefixes}"'" CACHE STRING|' \
	"${D}${qbase_dev}/${LIBDIR}/cmake/Qt6/Qt6Config.cmake"
grep -q "${qt_cmake_prefixes:-NONE}" "${D}${qbase_dev}/${LIBDIR}/cmake/Qt6/Qt6Config.cmake" || [ -z "$qt_cmake_prefixes" ] || die "Qt6Config.cmake prefix patch failed"

fixelf

for mod in "${QT_BUILT[@]}"; do
	PKG="dev-qt.${mod}"
	archive
done

if [ ${#QT_FAILED[@]} -gt 0 ]; then
	echo "WARNING: these Qt modules failed to build and were not packaged: ${QT_FAILED[*]}"
fi
