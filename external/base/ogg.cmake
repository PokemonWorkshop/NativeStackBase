include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# Ogg
#
# Declared on its own, rather than folded into vorbis, because libvorbis and
# FLAC both consume it and because it is a separate upstream release with its
# own pin.
#
# Targets exposed by this dependency:
#   Ogg::ogg
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package
  declare_default_native_dependency(ogg MODE sysroot)
elseif(LINUX)
  # Build from source in-tree
  declare_default_native_dependency(
    ogg
    MODE source_url
    SOURCE_URL https://downloads.xiph.org/releases/ogg/libogg-1.3.6.tar.xz
    SOURCE_HASH
      "SHA256=5c8253428e181840cd20d41f3ca16557a9cc04bad4a3d04cce84808677fa1061"
    OPTIONS BUILD_TESTING=OFF
  )
elseif(SWITCH)
  # Use portlib, through cmake/modules/switch/FindVORBIS.cmake which provides
  # ogg and vorbis together
  declare_default_native_dependency(ogg MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
