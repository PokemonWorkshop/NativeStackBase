# On Apple the loader knows no $ORIGIN, the extension's own directory is
# @loader_path. APPLE is an ordinary variable, so the branch can be taken on any
# host, as in the install-rpath cases.
include(RubyExtension)
set(APPLE TRUE)

add_library(
  Ruby::ruby INTERFACE IMPORTED GLOBAL
)
set_target_properties(
  Ruby::ruby
  PROPERTIES RUBY_DLEXT bundle
)
add_library(
  foo MODULE IMPORTED
)

nd_mark_as_ruby_extension(foo)

foreach(_prop IN ITEMS BUILD_RPATH INSTALL_RPATH)
  get_target_property(_value foo ${_prop})
  if(NOT _value STREQUAL "@loader_path")
    message(FATAL_ERROR "RUBY EXT: ${_prop} is '${_value}'")
  endif()
endforeach()
message(STATUS "RUBY EXT: LOADER PATH")
