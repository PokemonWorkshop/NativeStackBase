# A patch whose context no longer matches must fail, and the error has to name
# which patch and which tree - patch(1) alone only reports a line number.
include(PatchSeries)

set(_tree "${CMAKE_CURRENT_BINARY_DIR}/tree")
file(MAKE_DIRECTORY "${_tree}")
file(WRITE "${_tree}/hello.txt" "one\ntwo\nthree\n")

set(_patches "${CMAKE_CURRENT_BINARY_DIR}/patches")
file(WRITE "${_patches}/series" "stale.patch\n")
file(
  WRITE "${_patches}/stale.patch"
  "--- a/hello.txt
+++ b/hello.txt
@@ -1,3 +1,3 @@
 upstream
-moved
+MOVED
 away
"
)

nd_patch_series_command("${_patches}" _command)
execute_process(
  COMMAND ${_command}
  WORKING_DIRECTORY "${_tree}"
  RESULT_VARIABLE _result
  OUTPUT_VARIABLE _output
  ERROR_VARIABLE _output
)
if(_result EQUAL 0)
  message(FATAL_ERROR "a stale patch was accepted")
endif()
foreach(_expected IN
        ITEMS "Failed to apply 'stale.patch'" "${_patches}/stale.patch"
              "${_tree}" "Hunk #1 FAILED"
)
  if(NOT _output MATCHES "${_expected}")
    message(
      FATAL_ERROR "the diagnostic does not mention '${_expected}':\n${_output}"
    )
  endif()
endforeach()

message(STATUS "FAILURE REPORTED")
