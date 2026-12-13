# SHARED is a library others link, which Ruby cannot require. An extension is a
# MODULE.
include(RubyExtension)

add_library(
  Ruby::ruby INTERFACE IMPORTED GLOBAL
)
set_target_properties(
  Ruby::ruby
  PROPERTIES RUBY_DLEXT so
)
add_library(
  foo SHARED IMPORTED
)

nd_mark_as_ruby_extension(foo)
