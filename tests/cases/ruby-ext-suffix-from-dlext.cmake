# The suffix is Ruby's DLEXT as the Ruby::ruby target reports it, never a guess
# from the platform: macOS Ruby loads .bundle, MinGW Ruby loads .so DLLs.
include(RubyExtension)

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

get_target_property(_suffix foo SUFFIX)
if(NOT _suffix STREQUAL ".bundle")
  message(FATAL_ERROR "RUBY EXT: SUFFIX is '${_suffix}', expected '.bundle'")
endif()
message(STATUS "RUBY EXT: SUFFIX FROM DLEXT")
