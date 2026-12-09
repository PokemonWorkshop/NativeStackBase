# The harness is not NativeStackBase, so it has no _NATIVE_STACK_BASE_DIR cache
# entry; it carries the same external/base layout and stands in for it here.
set(_NATIVE_STACK_BASE_DIR ${CMAKE_CURRENT_SOURCE_DIR})

nd_import_base_dependency(demobase)

if(NOT ND_IMPORT_DEMO_BASE_VAR STREQUAL "reached")
  message(
    FATAL_ERROR
      "IMPORT: the base declaration file's variable did not reach the caller"
  )
endif()
