include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# SFML
#
# On desktop platform, we use the vanilla SFML 2.6.2 repo.
#
# Targets exposed by this dependency:
#   sfml-system
#   sfml-window
#   sfml-graphics
#   sfml-audio
# ##############################################################################

include(deps/base/freetype)

# sfml-audio's dependencies.
#
# ogg is not listed: SFML has no find_package() call for it, so it is included
# and published by vorbis and flac instead.
include(deps/base/openal)
include(deps/base/vorbis)
include(deps/base/flac)

if(ANDROID OR SWITCH)
  # Unsupported
  message(
    FATAL_ERROR
      "Trying to use vanilla desktop SFML on mobile device. You should use sfml-opengl-es2"
  )
elseif(WIN32 OR LINUX)
  # Build from source in-tree - CMake adapter required because SFML is a bad boy
  declare_default_native_dependency(
    SFML
    MODE cmake_adapter
    SCRIPT ${_NATIVE_STACK_BASE_DIR}/cmake/adapters/sfml-desktop/adapter.cmake
  )
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
