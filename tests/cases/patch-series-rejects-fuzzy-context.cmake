# patch(1) ignores up to two mismatched context lines by default and reports
# "succeeded ... with fuzz 2", so a hunk can land in the wrong place and still
# exit 0. The series is pinned to one upstream archive, where that is never a
# tolerable outcome, so the applier passes --fuzz=0. This patch changes the right
# lines but names the wrong context, and so must be refused.
include(PatchSeries)

set(_tree "${CMAKE_CURRENT_BINARY_DIR}/tree")
file(MAKE_DIRECTORY "${_tree}")
file(WRITE "${_tree}/hello.txt" "one\ntwo\nthree\n")

set(_patches "${CMAKE_CURRENT_BINARY_DIR}/patches")
file(WRITE "${_patches}/series" "fuzzy.patch\n")
file(
  WRITE "${_patches}/fuzzy.patch"
  "--- a/hello.txt
+++ b/hello.txt
@@ -1,3 +1,3 @@
 ONE
-two
+TWO
 three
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
  message(FATAL_ERROR "a patch with drifted context was applied:\n${_output}")
endif()

file(READ "${_tree}/hello.txt" _content)
if(NOT _content STREQUAL "one\ntwo\nthree\n")
  message(FATAL_ERROR "the tree was modified by a refused patch:\n${_content}")
endif()

message(STATUS "FUZZ REJECTED")
