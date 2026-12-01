# Stands in for the CMake config shipped inside a prebuilt package, found by
# bin_url mode after extraction and by bin_path mode in place.
add_library(
  NdFakeBinDep::NdFakeBinDep INTERFACE IMPORTED
)
set(NdFakeBinDep_FOUND TRUE)
