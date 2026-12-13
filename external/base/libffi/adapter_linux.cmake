# ##############################################################################
# libffi, Linux
#
# Builds libffi 3.8.0 with its own autotools configure and make, through
# ExternalProject, and exposes it as libffi::libffi.
#
# The recipe is the one in PokemonSDKBinaries,
# linux/x86_64/build-dependencies.sh, autotools_build():
#
#   ./configure --prefix=P --libdir=P/lib --disable-static --enable-shared \
#     --disable-docs --disable-multi-os-directory
#   make
#   make install
#
# --disable-multi-os-directory matters: otherwise GCC's multi-os directory sends
# the library to lib/../lib64, outside the lib/ this adapter installs from.
#
# Two things differ from it, in the artifacts and not in what gets compiled:
#
#   - Both the shared and the static library are built, whatever
#     BUILD_SHARED_LIBS says. The imported target follows BUILD_SHARED_LIBS, with
#     CMake's meaning for an undefined value: static.
#   - --with-pic. Without it libffi.a is not position independent, and cannot be
#     linked into a shared object, which is what a Ruby extension is. The release
#     builds the shared library only.
#
# The install prefix is the build tree. libffi records it only in libffi.pc and
# libffi.la, which are not installed, and not in the library itself.
# ##############################################################################

include(ExternalProject)
include(GNUInstallDirs)
include(ProcessorCount)

# ##############################################################################
# Pin
# ##############################################################################

# config/linux-x86_64-sources.lock
set(_libffi_version 3.8.0)
set(_libffi_url
    https://github.com/libffi/libffi/releases/download/v${_libffi_version}/libffi-${_libffi_version}.tar.gz
)
set(_libffi_hash
    SHA256=7da3e2d9a171eb0a038f592ecad3ff2bb2550f3496d87b3b29ad0cf4430c0db4
)
# The soname major is current - age of libtool-version in the source, 13:0:5
set(_libffi_soversion 8)

# ##############################################################################
# Preflight
# ##############################################################################

foreach(_tool sh make)
  find_program(_nd_libffi_${_tool} ${_tool})
  if(NOT _nd_libffi_${_tool})
    message(
      FATAL_ERROR
        "libffi adapter: '${_tool}' was not found. libffi is built with its own "
        "configure script, which needs a POSIX shell and make."
    )
  endif()
endforeach()

# ##############################################################################
# Build
# ##############################################################################

set(_libffi_stage ${CMAKE_CURRENT_BINARY_DIR}/libffi-install)

ProcessorCount(_libffi_jobs)
if(_libffi_jobs EQUAL 0)
  set(_libffi_jobs 1)
endif()

set(_libffi_shared ${_libffi_stage}/lib/libffi.so.${_libffi_soversion})
set(_libffi_static ${_libffi_stage}/lib/libffi.a)

ExternalProject_Add(
  libffi_ep
  URL ${_libffi_url}
  URL_HASH ${_libffi_hash}
  DOWNLOAD_EXTRACT_TIMESTAMP FALSE
  LOG_DOWNLOAD ON
  LOG_CONFIGURE ON
  LOG_BUILD ON
  LOG_UPDATE ON
  LOG_INSTALL ON
  LOG_OUTPUT_ON_FAILURE ON
  UPDATE_COMMAND ""
  CONFIGURE_COMMAND
    <SOURCE_DIR>/configure --prefix=${_libffi_stage}
    --libdir=${_libffi_stage}/lib --enable-shared --enable-static --with-pic
    --disable-docs --disable-multi-os-directory
  BUILD_COMMAND ${_nd_libffi_make} -j${_libffi_jobs}
  INSTALL_COMMAND ${_nd_libffi_make} install
  TEST_COMMAND ""
  BUILD_BYPRODUCTS ${_libffi_shared} ${_libffi_static}
)

# ##############################################################################
# Targets
# ##############################################################################

# An imported target's include directory has to exist when it is generated, and
# it only exists once the build has run.
file(MAKE_DIRECTORY ${_libffi_stage}/include)

if(BUILD_SHARED_LIBS)
  add_library(libffi::libffi SHARED IMPORTED GLOBAL)
  set_target_properties(
    libffi::libffi PROPERTIES IMPORTED_LOCATION ${_libffi_shared}
                              IMPORTED_SONAME libffi.so.${_libffi_soversion}
  )
else()
  add_library(libffi::libffi STATIC IMPORTED GLOBAL)
  set_target_properties(
    libffi::libffi PROPERTIES IMPORTED_LOCATION ${_libffi_static}
  )
endif()

target_include_directories(
  libffi::libffi
  INTERFACE ${_libffi_stage}/include
)
add_dependencies(libffi::libffi libffi_ep)

# ##############################################################################
# find_package
# ##############################################################################

# After the target, and with a version: the redirect then checks a requested
# version instead of accepting any.
set(libffi_VERSION ${_libffi_version})
nd_redirect_find_package(libffi)

# ##############################################################################
# Install
#
# The pkg-config and libtool files are left out: both record the build-tree
# prefix.
# ##############################################################################

install(FILES ${_libffi_stage}/include/ffi.h
              ${_libffi_stage}/include/ffitarget.h
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)
# Symlinks are copied as symlinks, so libffi.so -> libffi.so.8 survives
install(
  DIRECTORY ${_libffi_stage}/lib/
  DESTINATION ${CMAKE_INSTALL_LIBDIR}
  USE_SOURCE_PERMISSIONS FILES_MATCHING
  PATTERN "libffi.so*"
  PATTERN "libffi.a"
  # Directories that would otherwise be created empty
  PATTERN "pkgconfig" EXCLUDE
)
