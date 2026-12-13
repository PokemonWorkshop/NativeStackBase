include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# Ruby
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
# Windows the import library of the Ruby DLL. It is the same on every platform
# and does not depend on BUILD_SHARED_LIBS, Ruby is always built shared, since
# extensions are loaded by a ruby process. The ruby executable and the libruby it
# loads are installed alongside.
#
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32 OR LINUX)
  nd_import_base_dependency(openssl)
  nd_import_base_dependency(zlib)
  nd_import_base_dependency(yaml)
  nd_import_base_dependency(libffi)
  declare_default_native_dependency(
    ruby
    MODE cmake_adapter
    SCRIPT ${CMAKE_CURRENT_LIST_DIR}/ruby/adapter.cmake
  )
elseif(SWITCH)
  # The Switch build of Ruby is a separate, static, cross-compiled one
  message(FATAL_ERROR "Ruby is not provided on the Switch by this repository")
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
