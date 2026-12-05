# The top level maps dependency names to their override, so it must be an object.
set(ND_OVERRIDE_FILE "${ND_FIXTURES_DIR}/overrides/not-an-object.json")
nd_load_override_file()
