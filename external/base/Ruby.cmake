include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# Ruby
#
# ND_USE_SYSTEM_RUBY=ON uses the Ruby installed on the build machine instead,
# with the same target and properties. Nothing is installed then.
#
# Targets exposed by this dependency:
#   Ruby::ruby
#
# Properties exposed on the target:
#   RUBY_EXECUTABLE
#   RUBY_VERSION
#   RUBY_STDLIB_DIR
#   RUBY_DLEXT
#
# Ruby::ruby is what a native extension builds against: the headers, and on
# Windows the import library of the Ruby DLL. The ruby executable and the libruby it
# loads are installed alongside.
#
# ##############################################################################

if(ND_USE_SYSTEM_RUBY)
  # Through cmake/modules/common/FindRuby.cmake
  if(CMAKE_CROSSCOMPILING)
    message(
      FATAL_ERROR
        "ND_USE_SYSTEM_RUBY cannot be used in a cross build: the system Ruby "
        "is the one of the build machine, not of the target."
    )
  endif()
  declare_default_native_dependency(Ruby MODE sysroot)
elseif(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Build from source. zlib, libyaml and libffi are the MSYS2 packages, as in the
  # release, only OpenSSL is ours.
  nd_import_base_dependency(openssl)
  declare_default_native_dependency(
    Ruby
    MODE cmake_adapter
    SCRIPT ${CMAKE_CURRENT_LIST_DIR}/Ruby/adapter.cmake
  )
elseif(LINUX)
  # Build from source, against our own copy of every library Ruby links
  nd_import_base_dependency(openssl)
  nd_import_base_dependency(zlib)
  nd_import_base_dependency(yaml)
  nd_import_base_dependency(libffi)
  declare_default_native_dependency(
    Ruby
    MODE cmake_adapter
    SCRIPT ${CMAKE_CURRENT_LIST_DIR}/Ruby/adapter.cmake
  )
elseif(SWITCH)
  # The Switch build of Ruby is a separate, static, cross-compiled one
  message(FATAL_ERROR "Ruby is not provided on the Switch by this repository")
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
