# Nothing set _NATIVE_STACK_BASE_DIR, so NativeStackBase is not in the build. Left
# to include(), this would fail on a path starting at the filesystem root instead.
nd_import_base_dependency(demobase)
