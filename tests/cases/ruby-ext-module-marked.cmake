# A MODULE extension is what Ruby loads with require: foo.so, not libfoo.so, and
# finding the libraries installed beside it. The extension is an IMPORTED stand-in
# and Ruby::ruby a proxy: the harness has no language, so a real target could not
# be generated, and the helper only reads and sets properties anyway. Linux and
# other ELF hosts only: the other platforms have cases of their own.
include(RubyExtension)

add_library(
  Ruby::ruby INTERFACE IMPORTED GLOBAL
)
set_target_properties(
  Ruby::ruby
  PROPERTIES RUBY_DLEXT so
)
add_library(
  foo MODULE IMPORTED
)

nd_mark_as_ruby_extension(foo)

get_target_property(_prefix foo PREFIX)
if(NOT _prefix STREQUAL "")
  message(FATAL_ERROR "RUBY EXT: PREFIX is '${_prefix}', expected ''")
endif()
get_target_property(_suffix foo SUFFIX)
if(NOT _suffix STREQUAL ".so")
  message(FATAL_ERROR "RUBY EXT: SUFFIX is '${_suffix}', expected '.so'")
endif()
foreach(_prop IN ITEMS BUILD_RPATH INSTALL_RPATH)
  get_target_property(_value foo ${_prop})
  if(NOT _value STREQUAL "$ORIGIN")
    message(FATAL_ERROR "RUBY EXT: ${_prop} is '${_value}', expected '$ORIGIN'")
  endif()
endforeach()
message(STATUS "RUBY EXT: MODULE MARKED")
