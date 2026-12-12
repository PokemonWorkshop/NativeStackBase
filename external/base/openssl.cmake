include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# OpenSSL
#
# OpenSSL has no CMake build, so Windows and Linux go through one adapter that
# drives its own Configure / make through ExternalProject.
#
# Pinned to what PokemonSDKBinaries ships: 3.5.9, the 3.5 LTS branch.
#
# Targets exposed by this dependency:
#   OpenSSL::Crypto
#   OpenSSL::SSL
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32 OR LINUX)
  # Build from source - CMake adapter required because OpenSSL has no CMake build.
  # On Windows it has to run in an MSYS2 mingw32 shell.
  declare_default_native_dependency(
    openssl
    MODE cmake_adapter
    SCRIPT ${CMAKE_CURRENT_LIST_DIR}/openssl/adapter.cmake
  )
elseif(SWITCH)
  message(FATAL_ERROR "TODO")
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
