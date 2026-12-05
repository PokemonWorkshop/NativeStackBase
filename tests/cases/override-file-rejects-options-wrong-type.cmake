# Same check inside OPTIONS: a value may be a scalar or an array, never a nested object.
set(ND_OVERRIDE_FILE "${ND_FIXTURES_DIR}/overrides/options-wrong-type.json")
nd_load_override_file()
