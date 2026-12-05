# A path that does not exist is a typo, not an empty override.
set(ND_OVERRIDE_FILE "${CMAKE_CURRENT_BINARY_DIR}/no-such-override.json")
nd_load_override_file()
