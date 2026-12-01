# A relative BIN_PATH would be resolved against whichever directory happens to
# be current, so it is rejected outright rather than guessed at.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH fixtures/binpkg
)
