# The variable prefix does not always track the declared name: a dependency declared
# 'freetype' publishes FREETYPE_*, but one declared 'harfbuzz' may be read as HB_* by its
# consumer. PREFIX overrides the uppercased default.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

nd_redirect_find_package_legacy(
  NdFakeBinDep TARGETS NdFakeBinDep::NdFakeBinDep PREFIX NDCUSTOM
)

find_package(NdFakeBinDep REQUIRED)

if(NOT NDCUSTOM_LIBRARIES STREQUAL "NdFakeBinDep::NdFakeBinDep")
  message(FATAL_ERROR "LEGACY: NDCUSTOM_LIBRARIES is '${NDCUSTOM_LIBRARIES}'")
endif()
if(NDFAKEBINDEP_LIBRARIES)
  message(
    FATAL_ERROR
      "LEGACY: the default prefix was published too: '${NDFAKEBINDEP_LIBRARIES}'"
  )
endif()
message(STATUS "LEGACY: PREFIX HONOURED")
