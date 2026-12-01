# BIN_PATH names a host directory, which stays a host directory when cross
# compiling. A cross toolchain normally sets CMAKE_FIND_ROOT_PATH together with
# CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY, which would otherwise re-root the
# search under the sysroot and look for the config package at
# <sysroot><BIN_PATH> - a path that does not exist. NO_CMAKE_FIND_ROOT_PATH is
# what keeps the lookup on the host, so it is pinned here rather than left to be
# discovered on a Switch or Android build.
set(CMAKE_FIND_ROOT_PATH "${CMAKE_CURRENT_BINARY_DIR}/fake-sysroot")
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
file(MAKE_DIRECTORY "${CMAKE_FIND_ROOT_PATH}")

declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

if(NOT TARGET NdFakeBinDep::NdFakeBinDep)
  message(FATAL_ERROR "ROOT PATH: NdFakeBinDep::NdFakeBinDep NOT VISIBLE")
endif()
message(STATUS "ROOT PATH: HOST PATH HONOURED")
