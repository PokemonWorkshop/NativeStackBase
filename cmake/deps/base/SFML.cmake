include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# SFML
#
# On desktop platform, we use the vanilla SFML 2.6.2 repo. For mobile platforms,
# that requires GLES2 support (android, iOS, switch), we use a custom fork
#
# Targets exposed by this dependency:
#   sfml-system
#   sfml-window
#   sfml-graphics
#   sfml-audio
# ##############################################################################

include(deps/base/freetype)

if(ANDROID)
  # If android builds freetype from source, we might require patching SFML-opengl-es2
  # with the same patch as provided on desktop
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Build from source in-tree - CMake adapter required because SFML is a bad boy
  declare_default_native_dependency(
    SFML
    MODE cmake_adapter
    SCRIPT ${PROJECT_SOURCE_DIR}/cmake/adapters/sfml-desktop/adapter.cmake
  )
elseif(LINUX)
  # Build from source in-tree - CMake adapter required because SFML is a bad boy
  declare_default_native_dependency(
    SFML
    MODE cmake_adapter
    SCRIPT ${PROJECT_SOURCE_DIR}/cmake/adapters/sfml-desktop/adapter.cmake
  )
elseif(SWITCH)
  # Build from source in-tree
  declare_default_native_dependency(
    SFML
    MODE git_url
    GIT_URL git@github.com:Scorbutics/SFML-opengl-es2.git
    GIT_TAG 2061f9163f5919208590dddf037671467990e540
  )
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
