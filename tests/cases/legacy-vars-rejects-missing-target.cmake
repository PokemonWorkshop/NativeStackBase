# A target name that does not exist would otherwise be written into _LIBRARIES verbatim and
# fail far later, at generate time, as an unresolved link item. Catches the freetype trap in
# particular: Freetype::Freetype exists only in the installed package, while in-tree the same
# target is called freetype-interface.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

nd_redirect_find_package_legacy(NdFakeBinDep TARGETS NdFakeBinDep::NoSuchTarget)
