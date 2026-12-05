# string(JSON ... GET) on a member of the wrong type returns the raw JSON text and reports no
# error, so "MODE": ["source_url"] would silently become the string [ "source_url" ]. The
# loader checks the type instead of trusting the read.
set(ND_OVERRIDE_FILE "${ND_FIXTURES_DIR}/overrides/wrong-type.json")
nd_load_override_file()
