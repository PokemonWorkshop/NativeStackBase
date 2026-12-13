include_guard(GLOBAL)

# Helper functions for building native Ruby extensions with CMake

# nd_mark_as_ruby_extension()
#
# Mark the target <name> as a Ruby extension, setting appropriate properties.
# It will make the extension relocatable, and remove the `lib` prefix from the target.
#
# Usage:
#   nd_mark_as_ruby_extension(<name>)
#
# Arguments:
#   <name> - The target of the Ruby extension.
function(nd_mark_as_ruby_extension target_name)
  if(NOT TARGET ${target_name})
    message(
      FATAL_ERROR
        "Target ${target_name} not found. Please define it before marking it as a Ruby extension."
    )
  endif()

  get_target_property(_type ${target_name} TYPE)
  if(NOT _type STREQUAL "MODULE_LIBRARY" AND NOT _type STREQUAL
                                             "STATIC_LIBRARY"
  )
    message(FATAL_ERROR "A ruby extension must be MODULE (shared) or STATIC.")
  endif()

  if(NOT TARGET Ruby::ruby)
    message(
      FATAL_ERROR
        "Ruby::ruby target not found. Please import it with nd_import_base_dependency(Ruby) first."
    )
  endif()
  get_target_property(_dlext Ruby::ruby RUBY_DLEXT)
  if(_dlext STREQUAL "_dlext-NOTFOUND")
    message(
      FATAL_ERROR
        "Failed to get Ruby DLEXT. Please make sure Ruby is correctly imported."
    )
  endif()

  if(APPLE)
    set(_origin "@loader_path")
  else()
    set(_origin "$ORIGIN")
  endif()

  set_target_properties(
    ${target_name}
    PROPERTIES PREFIX "" # Ruby loads foo.so, not libfoo.so
               SUFFIX ".${_dlext}"
               BUILD_RPATH "${_origin}"
               INSTALL_RPATH "${_origin}"
  )
endfunction()
