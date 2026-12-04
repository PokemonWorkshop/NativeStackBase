# A redirected package carries no component information, so a component request cannot be
# checked against anything. FetchContent ignores such a request silently; this framework
# refuses it instead.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

find_package(NdFakeBinDep REQUIRED COMPONENTS extras)
