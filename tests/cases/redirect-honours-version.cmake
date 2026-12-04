# The generated version file carries the version the real config reported, so a genuine
# mismatch fails. CMake's own FetchContent writes one claiming every request is an exact
# match, because it cannot know an in-tree dependency's version; for a prebuilt package it is
# known, and accepting any version would hide a real mismatch.
#
# The fixture reports 1.2.3. Not REQUIRED, so an unsatisfied request sets _FOUND to false
# instead of stopping the configure, and both directions can be asserted in one case.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

find_package(NdFakeBinDep 99.0 QUIET)
if(NdFakeBinDep_FOUND)
  message(FATAL_ERROR "VERSION: 99.0 was satisfied by ${NdFakeBinDep_VERSION}")
endif()

find_package(NdFakeBinDep 1.0 QUIET)
if(NOT NdFakeBinDep_FOUND)
  message(FATAL_ERROR "VERSION: 1.0 was refused by ${NdFakeBinDep_VERSION}")
endif()

find_package(NdFakeBinDep 1.2.3 EXACT QUIET)
if(NOT NdFakeBinDep_FOUND)
  message(FATAL_ERROR "VERSION: exact 1.2.3 was refused")
endif()

message(STATUS "VERSION: MISMATCH REFUSED")
