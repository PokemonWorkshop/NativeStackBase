# The file is read before any repository code runs, so a repository declaring a different
# override for the same dependency meets the existing conflict check. That is the agreed
# behaviour: an override belongs in a user's file, never committed to a repository.
set(ND_OVERRIDE_FILE "${CMAKE_CURRENT_BINARY_DIR}/override.json")
file(
  WRITE "${ND_OVERRIDE_FILE}"
  "{
  \"demodep\": {
    \"MODE\": \"source_url\",
    \"SOURCE_URL\": \"${ND_DEP_ARCHIVE}\",
    \"SOURCE_HASH\": \"${ND_DEP_HASH}\",
    \"OPTIONS\": { \"DEMO_OTHER\": \"ON\" }
  }
}
"
)
nd_load_override_file()

declare_override_native_dependency(
  demodep
  MODE source_url
  SOURCE_URL "${ND_DEP_ARCHIVE}"
  SOURCE_HASH "${ND_DEP_HASH}"
  OPTIONS DEMO_OTHER=OFF
)
