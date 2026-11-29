include_guard(GLOBAL)

set(_ND_APPLY_PATCH_SERIES_SCRIPT
    "${CMAKE_CURRENT_LIST_DIR}/ApplyPatchSeries.cmake"
)

# nd_patch_series_command(<patches_dir> <out_var>)
#
# Returns in <out_var> a PATCH_COMMAND that applies every patch listed in
# <patches_dir>/series, in order, to the tree the command runs in.
#
# The series and the host's patch are checked here, at configure time rather than
# when the dependency is eventually populated.
#
# `patch` is used rather than `git apply` because we want patching to work with
# source tarball, which would require some tinkering.
function(nd_patch_series_command patches_dir out_var)
  set(_series_file "${patches_dir}/series")
  if(NOT EXISTS "${_series_file}")
    message(FATAL_ERROR "nd_patch_series_command: no series file at "
                        "'${_series_file}'"
    )
  endif()

  file(STRINGS "${_series_file}" _series REGEX "^[^#]")
  if(NOT _series)
    message(FATAL_ERROR "nd_patch_series_command: '${_series_file}' lists no "
                        "patches"
    )
  endif()
  foreach(_patch IN LISTS _series)
    if(NOT EXISTS "${patches_dir}/${_patch}")
      message(FATAL_ERROR "nd_patch_series_command: '${_series_file}' lists "
                          "'${_patch}', which does not exist"
      )
    endif()
  endforeach()

  find_program(ND_PATCH_EXECUTABLE NAMES patch REQUIRED)

  set(${out_var}
      "${CMAKE_COMMAND}" "-DND_PATCH_DIR=${patches_dir}"
      "-DND_PATCH_EXECUTABLE=${ND_PATCH_EXECUTABLE}" -P
      "${_ND_APPLY_PATCH_SERIES_SCRIPT}"
      PARENT_SCOPE
  )
endfunction()
