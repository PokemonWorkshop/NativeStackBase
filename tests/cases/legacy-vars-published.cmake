# A redirected package sets no variables of its own, so a consumer that reads them rather
# than linking the target gets nothing. This is what fills that gap.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

nd_redirect_find_package_legacy(NdFakeBinDep TARGETS NdFakeBinDep::NdFakeBinDep)

# The variables appear only once something executes the redirect, which is find_package().
find_package(NdFakeBinDep REQUIRED)

if(NOT NDFAKEBINDEP_LIBRARIES STREQUAL "NdFakeBinDep::NdFakeBinDep")
  message(FATAL_ERROR "LEGACY: _LIBRARIES is '${NDFAKEBINDEP_LIBRARIES}'")
endif()
if(NOT NDFAKEBINDEP_INCLUDE_DIRS MATCHES
   "TARGET_PROPERTY:NdFakeBinDep::NdFakeBinDep"
)
  message(FATAL_ERROR "LEGACY: _INCLUDE_DIRS is '${NDFAKEBINDEP_INCLUDE_DIRS}'")
endif()
if(NOT NDFAKEBINDEP_FOUND)
  message(FATAL_ERROR "LEGACY: _FOUND is not set")
endif()
message(STATUS "LEGACY: VARIABLES PUBLISHED")
