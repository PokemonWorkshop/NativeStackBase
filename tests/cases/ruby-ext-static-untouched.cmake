# A static extension is linked into the host, which calls its Init_ function
# directly: Ruby never loads it by name. Renaming it foo.so would make an archive
# that no linker looks for as a library, so it keeps the name it had.
include(RubyExtension)

add_library(
  Ruby::ruby INTERFACE IMPORTED GLOBAL
)
set_target_properties(
  Ruby::ruby
  PROPERTIES RUBY_DLEXT so
)
add_library(
  foo STATIC IMPORTED
)

nd_mark_as_ruby_extension(foo)

foreach(_prop IN ITEMS PREFIX SUFFIX BUILD_RPATH INSTALL_RPATH)
  get_target_property(_value foo ${_prop})
  if(NOT _value STREQUAL "_value-NOTFOUND")
    message(FATAL_ERROR "RUBY EXT: ${_prop} is '${_value}', expected unset")
  endif()
endforeach()
message(STATUS "RUBY EXT: STATIC UNTOUCHED")
