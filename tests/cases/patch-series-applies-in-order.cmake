# The series is an ordered list, not a set: the second patch here only applies to
# a tree the first has already touched.
include(PatchSeries)

set(_tree "${CMAKE_CURRENT_BINARY_DIR}/tree")
file(MAKE_DIRECTORY "${_tree}")
file(WRITE "${_tree}/hello.txt" "one\ntwo\nthree\n")

set(_patches "${CMAKE_CURRENT_BINARY_DIR}/patches")
file(WRITE "${_patches}/series"
     "# in order\n0001-two.patch\n0002-three.patch\n"
)
file(
  WRITE "${_patches}/0001-two.patch"
  "--- a/hello.txt
+++ b/hello.txt
@@ -1,3 +1,3 @@
 one
-two
+TWO
 three
"
)
file(
  WRITE "${_patches}/0002-three.patch"
  "--- a/hello.txt
+++ b/hello.txt
@@ -1,3 +1,3 @@
 one
 TWO
-three
+THREE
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
if(NOT _result EQUAL 0)
  message(FATAL_ERROR "the series failed to apply:\n${_output}")
endif()

file(READ "${_tree}/hello.txt" _content)
if(NOT _content STREQUAL "one\nTWO\nTHREE\n")
  message(FATAL_ERROR "unexpected result:\n${_content}")
endif()

message(STATUS "PATCH SERIES APPLIED")
