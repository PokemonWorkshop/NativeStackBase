# Each entry holds the keywords for one dependency, so it must be an object too.
set(ND_OVERRIDE_FILE "${ND_FIXTURES_DIR}/overrides/entry-not-an-object.json")
nd_load_override_file()
