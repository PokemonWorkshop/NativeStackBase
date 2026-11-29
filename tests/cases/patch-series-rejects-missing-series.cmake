# The series is the contract: a patches directory without one is a mistake worth
# reporting at configure time, not a dependency that quietly goes unpatched.
include(PatchSeries)

set(_dir "${CMAKE_CURRENT_BINARY_DIR}/no-series")
file(MAKE_DIRECTORY "${_dir}")

nd_patch_series_command("${_dir}" _command)
