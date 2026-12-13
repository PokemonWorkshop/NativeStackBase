# A DLL has no run-time search path: Windows looks beside the executable and on
# PATH. The extension still gets its name, but no RPATH that would mean nothing.
include(RubyExtension)
set(WIN32 TRUE)
set(UNIX FALSE)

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

get_target_property(_suffix foo SUFFIX)
if(NOT _suffix STREQUAL ".so")
  message(FATAL_ERROR "RUBY EXT: SUFFIX is '${_suffix}', expected '.so'")
endif()
foreach(_prop IN ITEMS BUILD_RPATH INSTALL_RPATH)
  get_target_property(_value foo ${_prop})
  if(_value)
    message(FATAL_ERROR "RUBY EXT: ${_prop} is '${_value}', expected unset")
  endif()
endforeach()
message(STATUS "RUBY EXT: NO RPATH ON WINDOWS")
