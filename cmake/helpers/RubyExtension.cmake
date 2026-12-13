include_guard(GLOBAL)

# Helper functions for building native Ruby extensions with CMake

# nd_mark_as_ruby_extension()
#
# Mark the target <name> as a Ruby extension, setting appropriate properties.
# Remove the lib prefix from the target and make a MODULE (shared) extension relocatable.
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

  if(_type STREQUAL "STATIC_LIBRARY")
    return()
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

  set_target_properties(
    ${target_name} PROPERTIES PREFIX "" # Ruby loads foo.so, not libfoo.so
                              SUFFIX ".${_dlext}"
  )

  if(APPLE)
    set(_origin "@loader_path")
  elseif(UNIX)
    set(_origin "$ORIGIN")
  endif()
  if(DEFINED _origin)
    set_target_properties(
      ${target_name} PROPERTIES BUILD_RPATH "${_origin}" INSTALL_RPATH
                                                         "${_origin}"
    )
  endif()
endfunction()
