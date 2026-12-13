#!/bin/sh
# One step of the Ruby build, for adapter.cmake. Run from the Ruby build
# directory, inside an MSYS2 mingw32 shell:
#
#   build_win32.sh configure <source> <prefix> <openssl-prefix> <baseruby>
#   build_win32.sh build <jobs>
#   build_win32.sh install <prefix>
#
# The commands are the ones in PokemonSDKBinaries, windows/x86/build.sh,
# ruby_build(). A script and not inline commands, for the paths: configure wants
# mixed (C:/...) paths, which cygpath makes, and a ';' in an argument would split
# a CMake command.
set -eu

case "${1:-}" in
configure)
  source=${2:?source} prefix=${3:?prefix} openssl=${4:?openssl} baseruby=${5:?baseruby}
  "$source/configure" \
    --host=i686-w64-mingw32 \
    --prefix="$(cygpath -m "$prefix")" \
    --with-baseruby="$baseruby" \
    --enable-shared \
    --enable-load-relative \
    --disable-install-doc \
    --disable-dtrace --disable-yjit --disable-rjit \
    --with-openssl-dir="$(cygpath -m "$openssl")" \
    --with-libyaml-dir="$(cygpath -m /mingw32)" \
    --with-libffi-dir="$(cygpath -m /mingw32)" \
    --with-out-ext=dbm,gdbm,readline
  ;;
build)
  make -j"${2:?jobs}"
  ;;
install)
  make install
  # The MSYS2 libraries Ruby's extensions link, next to ruby.exe where Windows
  # looks for them
  for dll in libyaml-0-2.dll libffi-8.dll zlib1.dll; do
    cp "/mingw32/bin/$dll" "${2:?prefix}/bin/"
  done
  ;;
*)
  echo "usage: build_win32.sh configure|build <jobs>|install <prefix>" >&2
  exit 2
  ;;
esac
