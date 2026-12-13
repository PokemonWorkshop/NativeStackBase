include(FindPackageHandleStandardArgs)

# Find the Ruby installed on the build machine.
#
# This answers find_package(Ruby) wherever it is called in the stack, in place
# of CMake's own FindRuby, when nothing redirects it: in `sysroot` mode, which
# external/base/Ruby.cmake selects with ND_USE_SYSTEM_RUBY. When the stack builds
# Ruby (external/base/Ruby/adapter.cmake) the redirect answers instead. Both
# expose the same target, properties and variables, so that a consumer cannot
# tell them apart.
#
# The values are read from the ruby itself, RbConfig, so this needs a ruby that
# runs here: it refuses a cross build. It also needs the headers, which a
# distribution may package apart (ruby-dev on Debian and Ubuntu).
#
# Pass -DRuby_EXECUTABLE=<path> to choose the ruby, the same variable as for
# CMake's FindRuby.
#
# Result variables:
#   Ruby_FOUND
#   Ruby_EXECUTABLE
#   Ruby_VERSION
#   Ruby_DLEXT          - RbConfig::CONFIG['DLEXT'], without the dot
#   Ruby_INCLUDE_DIRS
#   Ruby_LIBRARIES      - the Ruby::ruby target
#
# Targets:
#   Ruby::ruby          - what an extension builds against: the headers, the
#                         import library on Windows. Properties RUBY_EXECUTABLE,
#                         RUBY_VERSION, RUBY_DLEXT, RUBY_STDLIB_DIR.

if(CMAKE_CROSSCOMPILING)
  message(
    FATAL_ERROR
      "The system Ruby cannot be used in a cross build: its values are read by "
      "running it, and it would be the Ruby of the build machine, not of the "
      "target. If ND_USE_SYSTEM_RUBY is on, turn it off to build Ruby instead."
  )
endif()

find_program(Ruby_EXECUTABLE NAMES ruby)

if(Ruby_EXECUTABLE)
  # One key=value per line
  execute_process(
    COMMAND
      ${Ruby_EXECUTABLE} -e
      "%w[RUBY_PROGRAM_VERSION DLEXT rubylibdir rubyhdrdir rubyarchhdrdir libdir LIBRUBY].each { |k| puts \"#{k}=#{RbConfig::CONFIG[k]}\" }"
    OUTPUT_VARIABLE _ruby_config
    RESULT_VARIABLE _ruby_result
  )
  if(_ruby_result EQUAL 0)
    foreach(
      _key
      RUBY_PROGRAM_VERSION
      DLEXT
      rubylibdir
      rubyhdrdir
      rubyarchhdrdir
      libdir
      LIBRUBY
    )
      string(REGEX MATCH "(^|\n)${_key}=([^\n]*)" _ "${_ruby_config}")
      set(_ruby_${_key} "${CMAKE_MATCH_2}")
    endforeach()
  endif()

  # The headers are checked for, not assumed: they are often a separate package
  find_path(
    Ruby_INCLUDE_DIR ruby.h
    HINTS "${_ruby_rubyhdrdir}"
    NO_DEFAULT_PATH
  )
  find_path(
    Ruby_CONFIG_INCLUDE_DIR ruby/config.h
    HINTS "${_ruby_rubyarchhdrdir}"
    NO_DEFAULT_PATH
  )
  set(_ruby_required Ruby_EXECUTABLE Ruby_INCLUDE_DIR Ruby_CONFIG_INCLUDE_DIR)

  if(WIN32)
    # LIBRUBY is the import library of the Ruby DLL
    find_library(
      Ruby_IMPORT_LIBRARY
      NAMES "${_ruby_LIBRUBY}"
      HINTS "${_ruby_libdir}"
      NO_DEFAULT_PATH
    )
    list(APPEND _ruby_required Ruby_IMPORT_LIBRARY)
  endif()
endif()

set(Ruby_VERSION "${_ruby_RUBY_PROGRAM_VERSION}")
set(Ruby_DLEXT "${_ruby_DLEXT}")

find_package_handle_standard_args(
  Ruby
  REQUIRED_VARS ${_ruby_required}
  VERSION_VAR Ruby_VERSION
)
mark_as_advanced(
  Ruby_EXECUTABLE Ruby_INCLUDE_DIR Ruby_CONFIG_INCLUDE_DIR Ruby_IMPORT_LIBRARY
)

if(Ruby_FOUND AND NOT TARGET Ruby::ruby)
  add_library(Ruby::ruby INTERFACE IMPORTED GLOBAL)
  target_include_directories(
    Ruby::ruby INTERFACE "${Ruby_INCLUDE_DIR}" "${Ruby_CONFIG_INCLUDE_DIR}"
  )
  set_target_properties(
    Ruby::ruby
    PROPERTIES RUBY_EXECUTABLE "${Ruby_EXECUTABLE}"
               RUBY_VERSION "${Ruby_VERSION}"
               RUBY_DLEXT "${Ruby_DLEXT}"
               RUBY_STDLIB_DIR "${_ruby_rubylibdir}"
  )
  if(WIN32)
    # A Windows DLL cannot leave symbols undefined: extensions link the import
    # library of the Ruby DLL
    target_link_libraries(Ruby::ruby INTERFACE "${Ruby_IMPORT_LIBRARY}")
  elseif(APPLE)
    # Symbols are resolved from the ruby process that loads the bundle
    target_link_options(Ruby::ruby INTERFACE LINKER:-undefined,dynamic_lookup)
  elseif(LINUX)
    # Nothing to link: symbols are resolved from the ruby process that loads the
    # extension
  endif()
endif()

set(Ruby_INCLUDE_DIRS "${Ruby_INCLUDE_DIR}" "${Ruby_CONFIG_INCLUDE_DIR}")
set(Ruby_LIBRARIES Ruby::ruby)
