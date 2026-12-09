include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# Harfbuzz
#
# Targets exposed by this dependency:
#   harfbuzz::harfbuzz
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package
  declare_default_native_dependency(harfbuzz MODE sysroot)
elseif(LINUX)
  nd_import_base_dependency(freetype)

  # Build from source in-tree
  declare_default_native_dependency(
    harfbuzz
    MODE source_url
    SOURCE_URL
      https://github.com/harfbuzz/harfbuzz/releases/download/14.4.0/harfbuzz-14.4.0.tar.xz
    SOURCE_HASH
      "SHA256=2357ed966c6ced7bfa720b0640c0231065af01158fbea215093ffa15aed44371"
    OPTIONS HB_HAVE_FREETYPE=ON
            HB_HAVE_GLIB=OFF
            HB_HAVE_ICU=OFF
            HB_BUILD_UTILS=OFF
            HB_BUILD_TESTS=OFF
            HB_BUILD_SUBSET=OFF
            HB_BUILD_RASTER=OFF
            HB_BUILD_VECTOR=OFF
            HB_BUILD_GPU=OFF
  )
elseif(SWITCH)
  # Use portlib
  declare_default_native_dependency(harfbuzz MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()

# Define alias for harfbuzz::harfbuzz because the in-tree build only defines the bare target
#
# Defined here and not in the branch to cover override calls as well
if(NOT TARGET harfbuzz::harfbuzz)
  add_library(harfbuzz::harfbuzz ALIAS harfbuzz)
endif()
