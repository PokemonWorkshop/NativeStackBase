# ##############################################################################
# Ruby
#
# Builds Ruby 3.4.10 with its own autotools configure and make, through
# ExternalProject, and exposes it as Ruby::ruby.
#
#   Linux:   linux/x86_64/litergss/Dockerfile
#   Windows: windows/x86/build.sh, ruby_build()
#
# Ruby is always built --enable-shared, whatever BUILD_SHARED_LIBS says.
#
# NOT VERIFIED ON WINDOWS: that branch was only configured, never built.
# ##############################################################################

include(ExternalProject)
include(GNUInstallDirs)
include(ProcessorCount)

# ##############################################################################
# Pin
# ##############################################################################

set(_ruby_version 3.4.10)
set(_ruby_api_version 3.4.0)
set(_ruby_url
    https://cache.ruby-lang.org/pub/ruby/3.4/ruby-${_ruby_version}.tar.gz
)
set(_ruby_hash
    SHA256=ecee2d072a14f2d14347dd56dfd8fe5c3130abf5117bfaacbda0f4ef9cc429ec
)

# ##############################################################################
# Preflight
# ##############################################################################

foreach(_tool sh make)
  find_program(_nd_ruby_${_tool} ${_tool})
  if(NOT _nd_ruby_${_tool})
    message(
      FATAL_ERROR
        "Ruby adapter: '${_tool}' was not found. Ruby is built with its own "
        "configure script, which needs a POSIX shell and make."
    )
  endif()
endforeach()

# Ruby builds part of itself with a ruby, the "baseruby"
find_program(_nd_ruby_baseruby ruby)
if(NOT _nd_ruby_baseruby)
  message(
    FATAL_ERROR
      "Ruby adapter: no 'ruby' was found in PATH. Ruby needs an existing "
      "Ruby (3.0 or later) to build itself."
  )
endif()

if(WIN32)
  if(NOT "$ENV{MSYSTEM}" STREQUAL "MINGW32")
    message(
      FATAL_ERROR
        "Ruby adapter: the Windows build expects an MSYS2 MINGW32 shell "
        "(MSYSTEM=MINGW32), found '$ENV{MSYSTEM}'."
    )
  endif()
  # The release checks the same two things, windows/x86/build.sh
  execute_process(
    COMMAND ${_nd_ruby_baseruby} -e
            "print RUBY_VERSION, ' ', [0].pack('J').bytesize"
    OUTPUT_VARIABLE _ruby_baseruby_info
    RESULT_VARIABLE _ruby_baseruby_result
  )
  if(NOT _ruby_baseruby_result EQUAL 0 OR NOT _ruby_baseruby_info STREQUAL
                                          "${_ruby_version} 4"
  )
    message(
      FATAL_ERROR
        "Ruby adapter: the baseruby ${_nd_ruby_baseruby} reports "
        "'${_ruby_baseruby_info}', expected '${_ruby_version} 4' (Ruby "
        "${_ruby_version}, 32 bit). The release builds with RubyInstaller "
        "${_ruby_version} x86."
    )
  endif()
endif()

# ##############################################################################
# Dependencies prefix
#
# Ruby is given one prefix for all the libraries it links. The libraries that are
# built in this tree are installed or copied into it.
# ##############################################################################

set(_ruby_stage ${CMAKE_CURRENT_BINARY_DIR}/ruby-install)

ProcessorCount(_ruby_jobs)
if(_ruby_jobs EQUAL 0)
  set(_ruby_jobs 1)
endif()

if(LINUX)
  set(_ruby_deps ${CMAKE_CURRENT_BINARY_DIR}/ruby-deps)

  add_custom_target(
    ruby_deps
    # OpenSSL and libffi are installed in a stage directory of their own
    COMMAND ${CMAKE_COMMAND} -E copy_directory
            $<TARGET_FILE_DIR:OpenSSL::Crypto>/.. ${_ruby_deps}
    COMMAND ${CMAKE_COMMAND} -E copy_directory
            $<TARGET_FILE_DIR:libffi::libffi>/.. ${_ruby_deps}
    # zlib and libyaml are built by CMake in this tree
    # --prefix replaces the install prefix of those projects. DESTDIR, if the
    # caller has it set, would not be replaced but prepended.
    COMMAND ${CMAKE_COMMAND} -E env --unset=DESTDIR ${CMAKE_COMMAND} --install
            $<TARGET_FILE_DIR:ZLIB::ZLIB> --prefix ${_ruby_deps}
    COMMAND ${CMAKE_COMMAND} -E env --unset=DESTDIR ${CMAKE_COMMAND} --install
            $<TARGET_FILE_DIR:yaml> --prefix ${_ruby_deps}
    COMMENT "Assembling the libraries Ruby links"
  )
  add_dependencies(ruby_deps OpenSSL::Crypto libffi::libffi ZLIB::ZLIB yaml)

  set(_ruby_configure_args
      --prefix=${_ruby_stage}
      --disable-install-doc
      --enable-shared
      # Finds its libdir from where the executable is, so the tree can move
      --enable-load-relative
      # No absolute RUNPATH to the dependencies prefix: see LDFLAGS below
      --disable-rpath
      --with-openssl-dir=${_ruby_deps}
      --with-libyaml-dir=${_ruby_deps}
      --with-libffi-dir=${_ruby_deps}
      --with-zlib-dir=${_ruby_deps}
      # Not in the release, which has no GMP in its image. Without this, configure
      # picks up whichever libgmp the build machine happens to have.
      --without-gmp
  )
  # -I and -L: without them libruby, which links -lz, would take the system zlib.
  # As in the release, they point at the dependencies prefix.
  #
  # The RUNPATH is relative so that the install tree can move, which the release
  # gets from patchelf. libruby and ruby find what is next to them or in
  # ../lib, an extension (lib/ruby/3.4.0/<arch>/) finds lib/ three levels up.
  # '$$' goes through make and the quotes through the shell.
  set(_ruby_configure_env
      CPPFLAGS=-I${_ruby_deps}/include
      "LDFLAGS=-L${_ruby_deps}/lib -Wl,-rpath,'$$ORIGIN:$$ORIGIN/../lib:$$ORIGIN/../../..'"
  )
  set(_ruby_configure ${CMAKE_COMMAND} -E env ${_ruby_configure_env}
                      <SOURCE_DIR>/configure ${_ruby_configure_args}
  )
  set(_ruby_build ${_nd_ruby_make} -j${_ruby_jobs})
  # DESTDIR, if the caller has it set, would move the install out of the stage
  set(_ruby_install
      ${CMAKE_COMMAND}
      -E
      env
      --unset=DESTDIR
      ${_nd_ruby_make}
      install
      COMMAND
      ${CMAKE_COMMAND}
      -DDEPS=${_ruby_deps}
      -DDEST=${_ruby_stage}/lib
      -P
      ${CMAKE_CURRENT_LIST_DIR}/copy_runtime_libs.cmake
  )
  set(_ruby_exe ruby)
  set(_ruby_arch x86_64-linux)
  set(_ruby_dlext so)
  set(_ruby_libruby ${_ruby_stage}/lib/libruby.so.${_ruby_version})
  set(_ruby_depends ruby_deps)
elseif(WIN32)
  set(_ruby_script ${CMAKE_CURRENT_LIST_DIR}/build_win32.sh)

  # zlib, libyaml and libffi are the MSYS2 packages, found by configure in
  # /mingw32. OpenSSL is ours: the prefix that holds its lib/ and include/.
  set(_ruby_configure
      ${_nd_ruby_sh}
      ${_ruby_script}
      configure
      <SOURCE_DIR>
      ${_ruby_stage}
      $<TARGET_FILE_DIR:OpenSSL::Crypto>/..
      ${_nd_ruby_baseruby}
  )
  set(_ruby_build ${_nd_ruby_sh} ${_ruby_script} build ${_ruby_jobs})
  set(_ruby_install ${_nd_ruby_sh} ${_ruby_script} install ${_ruby_stage})

  # i386-mingw32 and msvcrt-ruby340 are what the release's ruby reports
  set(_ruby_exe ruby.exe)
  set(_ruby_arch i386-mingw32)
  # Extensions are DLLs named .so: configure.ac sets DLEXT=so for mingw (the
  # libruby DLL is SOEXT=dll)
  set(_ruby_dlext so)
  set(_ruby_dll ${_ruby_stage}/bin/msvcrt-ruby340.dll)
  set(_ruby_implib ${_ruby_stage}/lib/libmsvcrt-ruby340.dll.a)
  set(_ruby_libruby ${_ruby_dll} ${_ruby_implib})
  set(_ruby_depends OpenSSL::Crypto)
endif()

# ##############################################################################
# Build
# ##############################################################################

ExternalProject_Add(
  ruby_ep
  URL ${_ruby_url}
  URL_HASH ${_ruby_hash}
  DOWNLOAD_EXTRACT_TIMESTAMP FALSE
  LOG_DOWNLOAD ON
  LOG_CONFIGURE ON
  LOG_BUILD ON
  LOG_UPDATE ON
  LOG_INSTALL ON
  LOG_OUTPUT_ON_FAILURE ON
  UPDATE_COMMAND ""
  DEPENDS ${_ruby_depends}
  CONFIGURE_COMMAND ${_ruby_configure}
  BUILD_COMMAND ${_ruby_build}
  INSTALL_COMMAND ${_ruby_install}
  TEST_COMMAND ""
  BUILD_BYPRODUCTS ${_ruby_stage}/bin/${_ruby_exe} ${_ruby_libruby}
)

# ##############################################################################
# Targets
# ##############################################################################

# An imported target's include directories have to exist when it is generated,
# and they only exist once the build has run.
file(MAKE_DIRECTORY ${_ruby_stage}/include/ruby-${_ruby_api_version}
     ${_ruby_stage}/include/ruby-${_ruby_api_version}/${_ruby_arch}
)

# What an extension needs from Ruby: the headers, and nothing to link on an ELF
# platform, where extensions resolve Ruby's symbols from the process that loads
# them. This is not the libruby target of a static build, there is none.
add_library(
  Ruby::ruby INTERFACE IMPORTED GLOBAL
)
target_include_directories(
  Ruby::ruby
  INTERFACE ${_ruby_stage}/include/ruby-${_ruby_api_version}
            ${_ruby_stage}/include/ruby-${_ruby_api_version}/${_ruby_arch}
)
set_target_properties(
  Ruby::ruby
  PROPERTIES RUBY_EXECUTABLE ${_ruby_stage}/bin/${_ruby_exe}
             RUBY_VERSION ${_ruby_version}
             # RbConfig::CONFIG['DLEXT']. A fixed value, so that a consumer does
             # not have to run ruby at configure time, when it is not built yet.
             RUBY_DLEXT ${_ruby_dlext}
             RUBY_STDLIB_DIR ${_ruby_stage}/lib/ruby/${_ruby_api_version}
)
if(WIN32)
  # A Windows DLL cannot leave symbols undefined: extensions link the import
  # library of the Ruby DLL
  target_link_libraries(Ruby::ruby INTERFACE ${_ruby_implib})
endif()
add_dependencies(Ruby::ruby ruby_ep)

# ##############################################################################
# find_package
# ##############################################################################

# The variables are the ones CMake's FindRuby sets, which is what a consumer
# calling find_package(Ruby) reads.
set(Ruby_VERSION ${_ruby_version})
nd_redirect_find_package(Ruby)
nd_redirect_find_package_legacy(
  Ruby
  TARGETS
  Ruby::ruby
  PREFIX
  Ruby
  VARS
  Ruby_EXECUTABLE=${_ruby_stage}/bin/${_ruby_exe}
  Ruby_VERSION=${_ruby_version}
  Ruby_DLEXT=${_ruby_dlext}
)

# ##############################################################################
# Install
#
# ruby, libruby, the standard library and its extensions, the headers, and the
# libraries the extensions link, copied next to libruby. Like the release, the
# other executables (gem, irb, rake, ...) are left out. The
# pkg-config file records the build-tree prefix. The result is relocatable.
# ##############################################################################

install(PROGRAMS ${_ruby_stage}/bin/${_ruby_exe}
        DESTINATION ${CMAKE_INSTALL_BINDIR}
)
if(WIN32)
  # The DLLs go next to ruby.exe, never under lib/ (install_plan.md). That is
  # Ruby's own, and the MSYS2 libraries the build script copied next to it.
  install(
    DIRECTORY ${_ruby_stage}/bin/
    DESTINATION ${CMAKE_INSTALL_BINDIR}
    FILES_MATCHING
    PATTERN "*.dll"
  )
endif()
install(
  DIRECTORY ${_ruby_stage}/lib/
  DESTINATION ${CMAKE_INSTALL_LIBDIR}
  USE_SOURCE_PERMISSIONS
  PATTERN "pkgconfig" EXCLUDE
)
install(DIRECTORY ${_ruby_stage}/include/
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)
