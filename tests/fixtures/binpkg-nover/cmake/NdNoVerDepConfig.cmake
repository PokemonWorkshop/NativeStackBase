# A prebuilt package with no version file beside it, which is the case the generated
# redirect cannot report a version for.
add_library(
  NdNoVerDep::NdNoVerDep INTERFACE IMPORTED
)
set(NdNoVerDep_FOUND TRUE)
