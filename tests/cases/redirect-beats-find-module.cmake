# The case that matters. Module mode is searched before config mode, and CMake ships a find
# module for several of the dependencies this framework declares (Freetype, ZLIB, PNG,
# OpenAL, BZip2, OpenGL, X11) while a vendoring project may add its own. Such a module
# searches the host system and would resolve a different copy of the library than the one
# declared here. Only the redirects directory outranks it.
set(_decoy_dir "${CMAKE_CURRENT_BINARY_DIR}/decoy-modules")
file(
  WRITE "${_decoy_dir}/FindNdFakeBinDep.cmake"
  "# Stands in for a find module that would search the host system.
set(ND_DECOY_MODULE_RAN TRUE)
set(NdFakeBinDep_FOUND TRUE)
"
)
list(APPEND CMAKE_MODULE_PATH "${_decoy_dir}")

declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

find_package(NdFakeBinDep REQUIRED)

if(ND_DECOY_MODULE_RAN)
  message(
    FATAL_ERROR
      "REDIRECT: the find module ran, so module mode outranked the redirect"
  )
endif()
if(NOT NdFakeBinDep_CONFIG MATCHES "pkgRedirects")
  message(FATAL_ERROR "REDIRECT: resolved from '${NdFakeBinDep_CONFIG}'")
endif()
message(STATUS "REDIRECT: FIND MODULE BYPASSED")
