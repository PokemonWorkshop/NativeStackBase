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

nd_import_base_dependency(freetype)

# sfml-audio's dependencies.
#
# ogg is not listed: SFML has no find_package() call for it, so it is imported
# and published by vorbis and flac instead.
nd_import_base_dependency(openal)
nd_import_base_dependency(vorbis)
nd_import_base_dependency(flac)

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
    SCRIPT ${CMAKE_CURRENT_LIST_DIR}/SFML/adapter.cmake
  )
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
