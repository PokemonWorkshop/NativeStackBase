# A series holding nothing but comments means every patch was commented out,
# which would otherwise look exactly like a dependency that needs no patches.
include(PatchSeries)

set(_dir "${CMAKE_CURRENT_BINARY_DIR}/empty-series")
file(WRITE "${_dir}/series" "# everything here is commented out\n#real.patch\n")

nd_patch_series_command("${_dir}" _command)
