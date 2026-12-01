# The two prebuilt modes take different fields, and mixing them is a mistake
# worth reporting: a BIN_PATH silently ignored here would leave the caller
# thinking their local directory was used when the archive was downloaded.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_url
  BIN_URL "${ND_BIN_ARCHIVE}"
  BIN_HASH "${ND_BIN_HASH}"
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)
