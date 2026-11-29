# Applies a patch series to the tree this script runs in. Script mode only: build
# the command with nd_patch_series_command() rather than include()ing this file.
#
# Expects -DND_PATCH_DIR and -DND_PATCH_EXECUTABLE. The tree to patch is the
# working directory, which is where ExternalProject runs a PATCH_COMMAND; in
# script mode CMAKE_CURRENT_SOURCE_DIR is that directory.
#
# The series is validated by nd_patch_series_command() at configure time, so the
# only failure this has to report is a patch that does not apply.

cmake_minimum_required(VERSION 3.28)

if(NOT CMAKE_SCRIPT_MODE_FILE)
  message(FATAL_ERROR "ApplyPatchSeries.cmake is a cmake -P script")
endif()

foreach(_required IN ITEMS ND_PATCH_DIR ND_PATCH_EXECUTABLE)
  if(NOT DEFINED ${_required})
    message(FATAL_ERROR "ApplyPatchSeries: -D${_required}=... is required")
  endif()
endforeach()

file(STRINGS "${ND_PATCH_DIR}/series" _nd_series REGEX "^[^#]")

foreach(_nd_patch IN LISTS _nd_series)
  set(_nd_patch_path "${ND_PATCH_DIR}/${_nd_patch}")

  # --forward turns an already-applied patch into a failure rather than an offer
  # to reverse it, and --batch keeps patch from prompting for anything at all.
  # Both matter in a build step with no terminal attached.
  #
  # --fuzz=0 demands that the context match exactly. patch(1) otherwise ignores
  # up to two mismatched context lines and reports "succeeded ... with fuzz 2",
  # which for a series pinned to one upstream archive means a hunk can land in
  # the wrong place and still exit 0.
  execute_process(
    COMMAND "${ND_PATCH_EXECUTABLE}" -p1 --forward --batch --fuzz=0 -i
            "${_nd_patch_path}"
    RESULT_VARIABLE _nd_result
    OUTPUT_VARIABLE _nd_output
    ERROR_VARIABLE _nd_output
  )
  if(NOT _nd_result EQUAL 0)
    string(STRIP "${_nd_output}" _nd_output)
    message(
      FATAL_ERROR
        "Failed to apply '${_nd_patch}'.\n"
        "  patch file : ${_nd_patch_path}\n"
        "  source tree: ${CMAKE_CURRENT_SOURCE_DIR}\n"
        "  patch(1) exited ${_nd_result} and said:\n\n${_nd_output}\n"
    )
  endif()

  message(STATUS "Applied ${_nd_patch}")
endforeach()
