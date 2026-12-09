include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# Vorbis
#
# Targets exposed by this dependency:
#   Vorbis::vorbis
#   Vorbis::vorbisfile
#   Vorbis::vorbisenc
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package
  declare_default_native_dependency(vorbis MODE sysroot)
elseif(LINUX)
  # libvorbis calls find_package(Ogg)
  nd_import_base_dependency(ogg)

  # Build from source in-tree
  declare_default_native_dependency(
    vorbis
    MODE source_url
    SOURCE_URL https://downloads.xiph.org/releases/vorbis/libvorbis-1.3.7.tar.xz
    SOURCE_HASH
      "SHA256=b33cc4934322bcbf6efcbacf49e3ca01aadbea4114ec9589d1b1e9d20f72954b"
    OPTIONS BUILD_TESTING=OFF CMAKE_POLICY_VERSION_MINIMUM=3.5
  )
elseif(SWITCH)
  # Use portlib
  declare_default_native_dependency(vorbis MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()

# libvorbis declares no namespaced alias of its own
#
# Defined outside the branch above so that an override is covered too.
if(NOT TARGET Vorbis::vorbis)
  add_library(Vorbis::vorbis ALIAS vorbis)
endif()
if(NOT TARGET Vorbis::vorbisfile)
  add_library(Vorbis::vorbisfile ALIAS vorbisfile)
endif()
if(NOT TARGET Vorbis::vorbisenc)
  add_library(Vorbis::vorbisenc ALIAS vorbisenc)
endif()

# SFML 2.6.2 partially depends on legacy find_package variables for FLAC
# Also SFML folds ogg into the VORBIS package rather than looking for it separately.
nd_redirect_find_package_legacy(
  vorbis TARGETS Vorbis::vorbisenc Vorbis::vorbisfile Vorbis::vorbis Ogg::ogg
)
