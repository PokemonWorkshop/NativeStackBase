include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

# devkitPro ships a config package whose freetype target already declares the
# static closure (z, bz2, png, harfbuzz), so delegate to it instead of rebuilding
# that list here. CONFIG is explicit so this module cannot recurse into itself on
# a case-insensitive filesystem, and GLOBAL promotes the imported targets out of
# the directory that happened to call find_package().
find_package(freetype CONFIG QUIET GLOBAL)

if(TARGET freetype)
  get_target_property(
    FREETYPE_INCLUDE_DIRS freetype INTERFACE_INCLUDE_DIRECTORIES
  )
  set(FREETYPE_LIBRARY Freetype::Freetype)
  set(FREETYPE_LIBRARIES ${FREETYPE_LIBRARY})
endif()

find_package_handle_standard_args(
  Freetype
  REQUIRED_VARS FREETYPE_LIBRARY FREETYPE_INCLUDE_DIRS
  VERSION_VAR freetype_VERSION
)

if(FREETYPE_FOUND AND NOT TARGET switch::freetype)
  add_library(switch::freetype ALIAS freetype)
endif()
