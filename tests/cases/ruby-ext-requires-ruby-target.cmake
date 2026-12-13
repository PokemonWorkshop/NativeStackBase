include(RubyExtension)

add_library(
  foo MODULE IMPORTED
)

nd_mark_as_ruby_extension(foo)
