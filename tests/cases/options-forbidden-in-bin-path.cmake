# Same for a prebuilt taken from a local path.
declare_default_native_dependency(
  demodep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
  OPTIONS DEMO_OPT=ON
)
