# A typo in the series is caught while configuring, rather than once the
# dependency is populated - which for a cached source tree can be much later.
include(PatchSeries)

set(_dir "${CMAKE_CURRENT_BINARY_DIR}/missing-patch")
file(WRITE "${_dir}/series" "present.patch\nabsent.patch\n")
file(WRITE "${_dir}/present.patch" "")

nd_patch_series_command("${_dir}" _command)
