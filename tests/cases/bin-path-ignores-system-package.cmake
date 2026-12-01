# A package of the same name is reachable through CMAKE_PREFIX_PATH, but the
# directory given as BIN_PATH does not carry a config for it. bin_path must fail
# rather than quietly satisfy the dependency from the system: the whole point of
# the mode is that the named directory is what gets linked.
list(APPEND CMAKE_PREFIX_PATH "${ND_FIXTURES_DIR}/sysrootpkg")

# The binpkg directory provides NdFakeBinDep, not NdFakeDep.
declare_default_native_dependency(
  NdFakeDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)
