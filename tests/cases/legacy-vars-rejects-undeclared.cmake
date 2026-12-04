# The guard that earns its place. Called above the declaration, or with the name misspelled,
# there is no redirect yet and the helper would write a file nothing reads - silently, and
# looking exactly like success.
add_library(
  NdFakeBinDep::NdFakeBinDep INTERFACE IMPORTED GLOBAL
)

nd_redirect_find_package_legacy(NdFakeBinDep TARGETS NdFakeBinDep::NdFakeBinDep)
