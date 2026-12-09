include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# OpenAL Soft
#
# Note the SFML-opengl-es2 fork does route OpenAL through the legacy path
# (sfml_find_package(OpenAL INCLUDE "OPENAL_INCLUDE_DIR" LINK "OPENAL_LIBRARY")),
# so bringing that fork under this declaration would need those two names bound
# in its own adapter.
#
# Targets exposed by this dependency:
#   OpenAL::OpenAL
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Built from source
  #
  # The -include cstdint is a compiler workaround. 1.23.1 relies on a transitive
  # stdint include that newer GCC no longer provides.
  declare_default_native_dependency(
    openal
    MODE source_url
    SOURCE_URL
      https://github.com/kcat/openal-soft/archive/refs/tags/1.23.1.tar.gz
    SOURCE_HASH
      "SHA256=dfddf3a1f61059853c625b7bb03de8433b455f2f79f89548cbcbd5edca3d4a4a"
    OPTIONS ALSOFT_UTILS=OFF ALSOFT_EXAMPLES=OFF ALSOFT_TESTS=OFF
            BUILD_TESTING=OFF CMAKE_POLICY_VERSION_MINIMUM=3.5
            "CMAKE_CXX_FLAGS=${CMAKE_CXX_FLAGS} -include cstdint"
  )
elseif(LINUX)
  # Build from source in-tree
  #
  # Do not bump this pin casually: OpenAL 1.23.1 retains baseline compiler compatibility:
  # 1.24.3 fails on constexpr code.
  declare_default_native_dependency(
    openal
    MODE source_url
    SOURCE_URL
      https://github.com/kcat/openal-soft/archive/refs/tags/1.23.1.tar.gz
    SOURCE_HASH
      "SHA256=dfddf3a1f61059853c625b7bb03de8433b455f2f79f89548cbcbd5edca3d4a4a"
    OPTIONS ALSOFT_UTILS=OFF
            ALSOFT_EXAMPLES=OFF
            ALSOFT_TESTS=OFF
            ALSOFT_BACKEND_ALSA=ON
            ALSOFT_REQUIRE_ALSA=ON
            ALSOFT_BACKEND_PULSEAUDIO=OFF
            ALSOFT_BACKEND_PIPEWIRE=OFF
            ALSOFT_BACKEND_JACK=OFF
            ALSOFT_BACKEND_OSS=OFF
            ALSOFT_BACKEND_PORTAUDIO=OFF
            ALSOFT_BACKEND_SNDIO=OFF
            ALSOFT_BACKEND_SDL2=OFF
            ALSOFT_BACKEND_SDL3=OFF
            ALSOFT_INSTALL_CONFIG=OFF
            ALSOFT_INSTALL_HRTF_DATA=OFF
            ALSOFT_INSTALL_AMBDEC_PRESETS=OFF
            BUILD_TESTING=OFF
            CMAKE_POLICY_VERSION_MINIMUM=3.5
  )
elseif(SWITCH)
  # Use portlib
  declare_default_native_dependency(openal MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
