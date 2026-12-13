include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# Freetype
#
# Targets exposed by this dependency:
#   Freetype::Freetype
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package
  declare_default_native_dependency(freetype MODE sysroot)
elseif(LINUX)
  # Build from source in-tree
  #
  # FT_REQUIRE_ZLIB makes a missing answer an error: freetype would otherwise fall back,
  # silently, to its bundled copy.
  nd_import_base_dependency(zlib)
  declare_default_native_dependency(
    freetype
    MODE source_url
    SOURCE_URL
      https://github.com/freetype/freetype/archive/refs/tags/VER-2-14-3.zip
    SOURCE_HASH
      "SHA256=3f624983444f9e9149707853a792dc5a897f3afc9f23a9b8669c03ac564779d1"
    OPTIONS FT_DISABLE_HARFBUZZ=ON FT_DISABLE_PNG=ON FT_DISABLE_BROTLI=ON
            FT_DISABLE_BZIP2=ON FT_REQUIRE_ZLIB=ON
  )
elseif(SWITCH)
  # Use portlib
  declare_default_native_dependency(freetype MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()

# Define alias for Freetype::Freetype because in-tree build is nasty
# and does not define the Freetype::Freetype target itself
#
# Defined here and not in the branch to cover override calls as well
if(NOT TARGET Freetype::Freetype)
  add_library(Freetype::Freetype ALIAS freetype-interface)
endif()

# SFML 2.6.2 partially depends on legacy find_package variables for freetype
nd_redirect_find_package_legacy(freetype TARGETS Freetype::Freetype)
