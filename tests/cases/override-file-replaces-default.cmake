# End to end: the override in the file replaces the whole configuration, OPTIONS included.
# The default's DEMO_OPT=ON is not merged in, exactly as for a hand-written override.
#
# The JSON is generated here because it has to name the fixture archive, whose path depends
# on the build directory.
set(ND_OVERRIDE_FILE "${CMAKE_CURRENT_BINARY_DIR}/override.json")
file(
  WRITE "${ND_OVERRIDE_FILE}"
  "{
  \"demodep\": {
    \"MODE\": \"source_url\",
    \"SOURCE_URL\": \"${ND_DEP_ARCHIVE}\",
    \"SOURCE_HASH\": \"${ND_DEP_HASH}\",
    \"OPTIONS\": { \"DEMO_OTHER\": true }
  }
}
"
)
nd_load_override_file()

declare_default_native_dependency(
  demodep
  MODE source_url
  SOURCE_URL "${ND_DEP_ARCHIVE}"
  SOURCE_HASH "${ND_DEP_HASH}"
  OPTIONS DEMO_OPT=ON
)
