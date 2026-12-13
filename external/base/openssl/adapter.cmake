# ##############################################################################
# OpenSSL, Windows x86 (MSYS2 mingw32) and Linux x86-64
#
# The recipes are the ones in PokemonSDKBinaries:
#
#   Linux    linux/x86_64/build-dependencies.sh
#              ./Configure linux-x86_64 shared no-tests no-module \
#                --libdir=lib --openssldir=/etc/ssl
#   Windows  windows/x86/build.sh, openssl_build(), kept in build_win32.sh
#              perl Configure mingw shared no-tests no-module no-asm \
#                --libdir=lib --openssldir=etc/ssl
#
# Three things differ from the release builds, none of them in what gets compiled:
#
#   - Both install under a fixed prefix (/usr/local, /mingw32) through DESTDIR
#     into the build tree. Configure bakes the prefix into libcrypto (ENGINESDIR
#     and MODULESDIR), so a build-tree prefix would leak the checkout path into
#     the binary. The Windows release already does it this way.
#   - Linux adds $ORIGIN to the run-time search path of the libraries. Without
#     it, a relocated libssl falls back to the system libcrypto, whatever
#     version that is.
#   - --openssldir stays /etc/ssl on Linux, as in the release: that is where the
#     host's CA bundle is found.
#
# NOT VERIFIED ON WINDOWS. The DLL and import library names below
# (libcrypto-3.dll, libcrypto.dll.a) are OpenSSL's 32-bit mingw naming, written
# from its documentation and not from a build. Check them first if a build fails.
# ##############################################################################

include(ExternalProject)
include(GNUInstallDirs)
include(ProcessorCount)

# ##############################################################################
# Pin
# ##############################################################################

set(_openssl_version 3.5.9)
set(_openssl_url
    https://github.com/openssl/openssl/releases/download/openssl-${_openssl_version}/openssl-${_openssl_version}.tar.gz
)
set(_openssl_hash
    SHA256=603f5602e2eef00d77fbd429d34dcd5822bb301757a1bc9cdb24c670f1eb859a
)
string(REGEX MATCH "^[0-9]+" _openssl_major "${_openssl_version}")

# ##############################################################################
# Preflight
# ##############################################################################

if(WIN32)
  if(NOT "$ENV{MSYSTEM}" STREQUAL "MINGW32")
    message(
      FATAL_ERROR
        "OpenSSL adapter: this build has to run in an MSYS2 MINGW32 shell, "
        "MSYSTEM is '$ENV{MSYSTEM}'."
    )
  endif()

  find_program(_nd_openssl_sh sh)
  if(NOT _nd_openssl_sh)
    message(
      FATAL_ERROR "OpenSSL adapter: 'sh' was not found in the MSYS2 shell."
    )
  endif()

  # perl has to be the MSYS one, at /usr/bin/perl, which only the MSYS shell can
  # resolve. A perl found by find_program() could be any other, and is not used.
  set(_openssl_tools perl make)
  set(_openssl_tool_checks "test -x /usr/bin/perl" "command -v make")
  foreach(_tool _check IN ZIP_LISTS _openssl_tools _openssl_tool_checks)
    execute_process(
      COMMAND ${_nd_openssl_sh} -c "${_check}"
      RESULT_VARIABLE _result
      OUTPUT_QUIET ERROR_QUIET
    )
    if(NOT _result EQUAL 0)
      message(
        FATAL_ERROR
          "OpenSSL adapter: '${_tool}' was not found in the MSYS2 shell. OpenSSL "
          "is built with its own Configure script, which needs perl and make "
          "(pacman -S perl make)."
      )
    endif()
  endforeach()
elseif(LINUX)
  if(NOT CMAKE_SYSTEM_PROCESSOR MATCHES "^(x86_64|AMD64)$")
    message(
      FATAL_ERROR
        "OpenSSL adapter: only linux-x86_64 is pinned, got '${CMAKE_SYSTEM_PROCESSOR}'"
    )
  endif()

  foreach(_tool perl make)
    find_program(_nd_openssl_${_tool} ${_tool})
    if(NOT _nd_openssl_${_tool})
      message(
        FATAL_ERROR
          "OpenSSL adapter: '${_tool}' was not found. OpenSSL is built with its "
          "own Configure script, which needs perl and make."
      )
    endif()
  endforeach()
endif()

# ##############################################################################
# Platform recipe
#
# Where `make install_sw` lands: <stage><prefix>/{include,lib[,bin]}
# ##############################################################################

set(_openssl_stage ${CMAKE_CURRENT_BINARY_DIR}/openssl-install)

ProcessorCount(_openssl_jobs)
if(_openssl_jobs EQUAL 0)
  set(_openssl_jobs 1)
endif()

if(WIN32)
  set(_openssl_root ${_openssl_stage}/mingw32)
  set(_openssl_script ${CMAKE_CURRENT_LIST_DIR}/build_win32.sh)

  # The steps are in a script and not inline: they set MSYS2_ARG_CONV_EXCL, a
  # ';'-separated list, and ';' would split a CMake command argument.
  set(_openssl_configure ${_nd_openssl_sh} ${_openssl_script} configure)
  set(_openssl_build ${_nd_openssl_sh} ${_openssl_script} build
                     ${_openssl_jobs}
  )
  set(_openssl_install ${_nd_openssl_sh} ${_openssl_script} install
                       ${_openssl_stage}
  )

  # The shared libraries: a DLL and the import library to link against
  foreach(_lib crypto ssl)
    set(_openssl_shared_${_lib}
        ${_openssl_root}/bin/lib${_lib}-${_openssl_major}.dll
    )
    set(_openssl_implib_${_lib} ${_openssl_root}/lib/lib${_lib}.dll.a)
  endforeach()

  # What the static libcrypto needs from the system: Libs.private in libcrypto.pc
  set(_openssl_static_system_libs ws2_32 gdi32 advapi32 crypt32 user32)
elseif(LINUX)
  set(_openssl_prefix /usr/local)
  set(_openssl_root ${_openssl_stage}${_openssl_prefix})

  # '$$ORIGIN' goes through the Makefile and then a shell: '$$' survives the
  # first, the quotes the second.
  set(_openssl_configure
      ${_nd_openssl_perl}
      Configure
      linux-x86_64
      shared
      no-tests
      no-module
      --prefix=${_openssl_prefix}
      --libdir=lib
      --openssldir=/etc/ssl
      "-Wl,-rpath,'$$ORIGIN'"
  )
  set(_openssl_build ${_nd_openssl_make} -j${_openssl_jobs})
  set(_openssl_install ${_nd_openssl_make} install_sw DESTDIR=${_openssl_stage})

  foreach(_lib crypto ssl)
    set(_openssl_shared_${_lib}
        ${_openssl_root}/lib/lib${_lib}.so.${_openssl_major}
    )
  endforeach()

  # What the static libcrypto needs from the system: Libs.private in libcrypto.pc
  set(_openssl_static_system_libs ${CMAKE_DL_LIBS} pthread)
endif()

# ##############################################################################
# Build
# ##############################################################################

set(_openssl_byproducts
    ${_openssl_shared_crypto} ${_openssl_shared_ssl}
    ${_openssl_root}/lib/libcrypto.a ${_openssl_root}/lib/libssl.a
)
if(WIN32)
  list(APPEND _openssl_byproducts ${_openssl_implib_crypto}
       ${_openssl_implib_ssl}
  )
endif()

ExternalProject_Add(
  openssl_ep
  URL ${_openssl_url}
  URL_HASH ${_openssl_hash}
  DOWNLOAD_EXTRACT_TIMESTAMP FALSE
  LOG_DOWNLOAD ON
  LOG_CONFIGURE ON
  LOG_BUILD ON
  LOG_UPDATE ON
  LOG_INSTALL ON
  LOG_OUTPUT_ON_FAILURE ON
  # Configure writes into the source tree
  BUILD_IN_SOURCE TRUE
  UPDATE_COMMAND ""
  CONFIGURE_COMMAND ${_openssl_configure}
  BUILD_COMMAND ${_openssl_build}
  INSTALL_COMMAND ${_openssl_install}
  TEST_COMMAND ""
  BUILD_BYPRODUCTS ${_openssl_byproducts}
)

# ##############################################################################
# Targets
# ##############################################################################

# An imported target's include directory has to exist when it is generated, and
# it only exists once the build has run.
file(MAKE_DIRECTORY ${_openssl_root}/include)

foreach(_name Crypto SSL)
  string(TOLOWER ${_name} _lib)

  if(BUILD_SHARED_LIBS)
    add_library(OpenSSL::${_name} SHARED IMPORTED GLOBAL)
    set_target_properties(
      OpenSSL::${_name} PROPERTIES IMPORTED_LOCATION ${_openssl_shared_${_lib}}
    )
    if(WIN32)
      set_target_properties(
        OpenSSL::${_name} PROPERTIES IMPORTED_IMPLIB ${_openssl_implib_${_lib}}
      )
    elseif(LINUX)
      set_target_properties(
        OpenSSL::${_name} PROPERTIES IMPORTED_SONAME
                                     lib${_lib}.so.${_openssl_major}
      )
    endif()
  else()
    add_library(OpenSSL::${_name} STATIC IMPORTED GLOBAL)
    set_target_properties(
      OpenSSL::${_name} PROPERTIES IMPORTED_LOCATION
                                   ${_openssl_root}/lib/lib${_lib}.a
    )
  endif()

  target_include_directories(
    OpenSSL::${_name} INTERFACE ${_openssl_root}/include
  )
  add_dependencies(OpenSSL::${_name} openssl_ep)
endforeach()

target_link_libraries(
  OpenSSL::SSL
  INTERFACE OpenSSL::Crypto
)
if(NOT BUILD_SHARED_LIBS)
  target_link_libraries(
    OpenSSL::Crypto INTERFACE ${_openssl_static_system_libs}
  )
endif()

# ##############################################################################
# find_package
# ##############################################################################

# After the targets, and with a version: the redirect then checks a requested
# version instead of accepting any.
set(openssl_VERSION ${_openssl_version})
nd_redirect_find_package(openssl)

# ##############################################################################
# Install
#
# The pkg-config files and OpenSSL's own CMake package are left out: both record
# the fixed prefix above.
# ##############################################################################

install(DIRECTORY ${_openssl_root}/include/openssl
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)

if(WIN32)
  # DLLs go to bin/, never lib/: the SDK's layout check rejects a DLL under lib/
  install(FILES ${_openssl_shared_crypto} ${_openssl_shared_ssl}
          DESTINATION ${CMAKE_INSTALL_BINDIR}
  )
  install(FILES ${_openssl_implib_crypto} ${_openssl_implib_ssl}
                ${_openssl_root}/lib/libcrypto.a ${_openssl_root}/lib/libssl.a
          DESTINATION ${CMAKE_INSTALL_LIBDIR}
  )
elseif(LINUX)
  # Symlinks are copied as symlinks, so libssl.so -> libssl.so.3 survives
  install(
    DIRECTORY ${_openssl_root}/lib/
    DESTINATION ${CMAKE_INSTALL_LIBDIR}
    USE_SOURCE_PERMISSIONS FILES_MATCHING
    PATTERN "libcrypto.so*"
    PATTERN "libcrypto.a"
    PATTERN "libssl.so*"
    PATTERN "libssl.a"
    # Directories that would otherwise be created empty
    PATTERN "cmake" EXCLUDE
    PATTERN "pkgconfig" EXCLUDE
    PATTERN "engines-3" EXCLUDE
    PATTERN "ossl-modules" EXCLUDE
  )
endif()
