# VARS is the escape hatch for names no convention predicts. SFML reads VORBISFILE_LIBRARY
# and VORBISENC_LIBRARY, which no <PREFIX>_LIBRARIES rule produces, and a consumer that
# appends a path suffix to an include dir needs literal paths rather than the generator
# expression the helper publishes.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

nd_redirect_find_package_legacy(
  NdFakeBinDep TARGETS NdFakeBinDep::NdFakeBinDep VARS
  ND_EXTRA_LIBRARY=NdFakeBinDep::NdFakeBinDep
  "ND_EXTRA_LITERAL_DIRS=/opt/one/include;/opt/two/include"
)

find_package(NdFakeBinDep REQUIRED)

if(NOT ND_EXTRA_LIBRARY STREQUAL "NdFakeBinDep::NdFakeBinDep")
  message(FATAL_ERROR "LEGACY: ND_EXTRA_LIBRARY is '${ND_EXTRA_LIBRARY}'")
endif()
# A list-valued entry has to survive the round trip through the generated file.
if(NOT ND_EXTRA_LITERAL_DIRS STREQUAL "/opt/one/include;/opt/two/include")
  message(
    FATAL_ERROR "LEGACY: ND_EXTRA_LITERAL_DIRS is '${ND_EXTRA_LITERAL_DIRS}'"
  )
endif()
message(STATUS "LEGACY: EXTRA VARS WRITTEN")
