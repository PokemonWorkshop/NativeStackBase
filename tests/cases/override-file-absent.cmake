# With ND_OVERRIDE_FILE unset the loader must do nothing at all, so the default declaration
# is used as written. This is the normal case for every build that does not pass the flag.
nd_load_override_file()

declare_default_native_dependency(
  demodep
  MODE source_url
  SOURCE_URL "${ND_DEP_ARCHIVE}"
  SOURCE_HASH "${ND_DEP_HASH}"
  OPTIONS DEMO_OPT=ON
)
