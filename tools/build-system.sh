#!/bin/sh
# Independent source builds. Never copy an Alien share directory.
set -eu
prefix=${1:?prefix required}
linkage=${2:?static or shared required}
case "$linkage" in static) shared=OFF; static_flag=-DRMLUI_STATIC_LIB;; shared) shared=ON; static_flag=;; *) exit 2;; esac
root=$(pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fL --retry 3 https://github.com/sammycage/lunasvg/archive/refs/tags/v3.5.0.tar.gz -o "$work/luna.tar.gz"
echo "1abf1472ee6c4d19797916e8cc3c2e4b628e0d81178ffac60bdb0d457e32c690  $work/luna.tar.gz" | sha256sum -c -
tar -xzf "$work/luna.tar.gz" -C "$work"
cmake -S "$work/lunasvg-3.5.0" -B "$work/luna-build" \
  -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_INSTALL_LIBDIR=lib \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS="$shared" \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DLUNASVG_BUILD_EXAMPLES=OFF
cmake --build "$work/luna-build" --parallel 2
cmake --install "$work/luna-build"
curl -fL --retry 3 https://github.com/mikke89/RmlUi/archive/refs/tags/6.3.tar.gz -o "$work/rml.tar.gz"
echo "d977298bb6147610e5984d5db85ddf284020d655a8713913f6982074f1dbdede  $work/rml.tar.gz" | sha256sum -c -
tar -xzf "$work/rml.tar.gz" -C "$work"
source="$work/RmlUi-6.3"
# First build the original SVG cache, with only CMake's Threads dependency fixed.
(cd "$source" && patch -p1 < "$root/patches/0002-svg-threads.patch")
cmake -S "$source" -B "$work/rml-build" \
  -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_INSTALL_LIBDIR=lib \
  -DCMAKE_PREFIX_PATH="$prefix" -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS="$shared" -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DRMLUI_SVG_PLUGIN=ON -DRMLUI_SAMPLES=OFF -DBUILD_TESTING=OFF
cmake --build "$work/rml-build" --parallel 2
cmake --install "$work/rml-build"
export PKG_CONFIG_PATH="$prefix/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export LD_LIBRARY_PATH="$prefix/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
# Do not reuse flags or package metadata from an Alien installation.
cat > "$prefix/lib/pkgconfig/rmlui.pc" <<PC
prefix=\${pcfiledir}/../..
libdir=\${prefix}/lib
includedir=\${prefix}/include
Name: RmlUi
Description: Independently built RmlUi core and debugger with SVG
Version: 6.3
Requires: freetype2 lunasvg
Libs: -L\${libdir} -lrmlui_debugger -lrmlui
Cflags: -I\${includedir} -std=c++17 $static_flag
PC
c++ $(pkg-config --cflags rmlui) "$root/inc/svg-probe.cpp" $(pkg-config --static --libs rmlui) -o "$work/probe"
if (cd "$work" && ./probe > negative.log 2>&1); then
  echo 'ERROR: unpatched SVG cache unexpectedly passed' >&2
  exit 1
fi
grep 'SVG draw sent to another RenderInterface' "$work/negative.log"
perl inc/apply-patches.pl "$source"
cmake --build "$work/rml-build" --parallel 2
cmake --install "$work/rml-build"
c++ $(pkg-config --cflags rmlui) "$root/inc/svg-probe.cpp" $(pkg-config --static --libs rmlui) -o "$work/probe"
(cd "$work" && ./probe)
