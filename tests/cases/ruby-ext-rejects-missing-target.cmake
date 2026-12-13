include(RubyExtension)

add_library(
  Ruby::ruby INTERFACE IMPORTED GLOBAL
)
set_target_properties(
  Ruby::ruby
  PROPERTIES RUBY_DLEXT so
)

nd_mark_as_ruby_extension(foo)
