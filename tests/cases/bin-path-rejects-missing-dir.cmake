# A path that does not exist names the path in the error, rather than leaving
# find_package to report that it could not find a config package.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/no-such-prebuilt-dir"
)
