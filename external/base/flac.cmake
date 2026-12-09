include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# FLAC
#
# Targets exposed by this dependency:
#   FLAC::FLAC
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package
  declare_default_native_dependency(flac MODE sysroot)
elseif(LINUX)
  # FLAC calls find_package(Ogg) when WITH_OGG is on
  nd_import_base_dependency(ogg)

  # Note: BUILD_CXXLIBS=OFF drops libFLAC++, unused but shipped nonetheless by MSYS2
  declare_default_native_dependency(
    flac
    MODE source_url
    SOURCE_URL https://downloads.xiph.org/releases/flac/flac-1.5.0.tar.xz
    SOURCE_HASH
      "SHA256=f2c1c76592a82ffff8413ba3c4a1299b6c7ab06c734dee03fd88630485c2b920"
    OPTIONS BUILD_CXXLIBS=OFF BUILD_PROGRAMS=OFF BUILD_EXAMPLES=OFF
            INSTALL_MANPAGES=OFF BUILD_TESTING=OFF
  )
elseif(SWITCH)
  # Use portlib
  declare_default_native_dependency(flac MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()

# SFML 2.6.2 partially depends on legacy find_package variables for FLAC
nd_redirect_find_package_legacy(flac TARGETS FLAC::FLAC)
