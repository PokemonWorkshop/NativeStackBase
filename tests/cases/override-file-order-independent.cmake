# The reason the loader records instead of fetching.
#
# string(JSON MEMBER) returns names in sorted order, so 'AAadapterDep' is read before
# 'NdFakeBinDep'. The adapter needs NdFakeBinDep::NdFakeBinDep to already exist, exactly like
# the SFML adapter needs Freetype::Freetype. Fetching in the order the entries are read would
# therefore fail.
#
# Because overrides are only recorded, the fetch order is the order of the declarations
# below, which is where the real dependency order is expressed.
set(ND_OVERRIDE_FILE "${ND_FIXTURES_DIR}/overrides/order.json")
nd_load_override_file()

declare_default_native_dependency(NdFakeBinDep MODE sysroot)
declare_default_native_dependency(AAadapterDep MODE sysroot)
