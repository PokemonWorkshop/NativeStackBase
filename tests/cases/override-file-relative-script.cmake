# A relative path is resolved against the directory holding the override file, which is what
# someone hand-writing that file expects. The fixture names "plain-adapter.cmake", with no
# directory part, and it sits next to the JSON.
set(ND_OVERRIDE_FILE "${ND_FIXTURES_DIR}/overrides/relative-script.json")
nd_load_override_file()

declare_default_native_dependency(NdAdapterDep MODE sysroot)
