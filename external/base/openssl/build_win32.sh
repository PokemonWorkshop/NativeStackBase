#!/bin/sh
# One step of the OpenSSL build, for adapter_win32.cmake. Run from the OpenSSL
# source directory, inside an MSYS2 mingw32 shell:
#
#   build_win32.sh configure
#   build_win32.sh build <jobs>
#   build_win32.sh install <destdir>
#
# This is a script and not inline commands because MSYS2_ARG_CONV_EXCL takes a
# ';'-separated list, and ';' would split a CMake command argument.
#
# The commands are the ones in PokemonSDKBinaries, windows/x86/build.sh,
# openssl_build(). Note /usr/bin/perl: Configure needs the MSYS perl, not a
# mingw or Strawberry one that may come first in PATH.
set -eu

case "${1:-}" in
configure)
  # Blank the global flags: in-tree compilation uses relative source paths, and
  # the flags would otherwise record workspace paths in OpenSSL's build info.
  CPPFLAGS= LDFLAGS= CFLAGS=-O2 CXXFLAGS=-O2 \
    MSYS2_ARG_CONV_EXCL='--prefix=;--openssldir=' \
    /usr/bin/perl Configure mingw shared no-tests no-module no-asm \
    --prefix=/mingw32 --libdir=lib --openssldir=etc/ssl
  ;;
build)
  MSYS2_ARG_CONV_EXCL='-DENGINESDIR=;-DMODULESDIR=;-DOPENSSLDIR=;-DINSTALLTOP=' \
    make -j"${2:?jobs}"
  ;;
install)
  make install_sw DESTDIR="${2:?destdir}"
  ;;
*)
  echo "usage: build_win32.sh configure|build <jobs>|install <destdir>" >&2
  exit 2
  ;;
esac
