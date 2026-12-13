# A Ruby::ruby that does not come from this stack carries no RUBY_DLEXT. Failing
# beats naming the extension foo. and Ruby not finding it.
include(RubyExtension)

add_library(
  Ruby::ruby INTERFACE IMPORTED GLOBAL
)
add_library(
  foo MODULE IMPORTED
)

nd_mark_as_ruby_extension(foo)
