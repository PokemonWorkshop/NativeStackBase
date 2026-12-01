# Same, for a dependency already compiled at a local path.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

if(NOT TARGET NdFakeBinDep::NdFakeBinDep)
  message(
    FATAL_ERROR
      "SCOPE declarer: NdFakeBinDep::NdFakeBinDep is missing even where it was declared"
  )
endif()
message(STATUS "SCOPE declarer: VISIBLE")
