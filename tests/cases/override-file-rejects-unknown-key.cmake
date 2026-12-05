# An unknown keyword is rejected by declare_override_native_dependency(), which the loader
# calls. There is deliberately no second validator in the loader to keep in step with it.
set(ND_OVERRIDE_FILE "${ND_FIXTURES_DIR}/overrides/unknown-key.json")
nd_load_override_file()
