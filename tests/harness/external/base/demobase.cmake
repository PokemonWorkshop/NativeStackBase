# A base dependency declaration, as nd_import_base_dependency() finds it.
message(STATUS "IMPORT: BASE FILE INCLUDED")
set(ND_IMPORT_DEMO_BASE_VAR reached)

# An adapter belongs beside the declaration that uses it, and the declaration is
# what names it. The path is relative to this file, so neither the importing
# project nor _NATIVE_STACK_BASE_DIR appears in it.
if(ND_IMPORT_DEMO_WITH_ADAPTER)
  include(${CMAKE_CURRENT_LIST_DIR}/demobase/adapter.cmake)
endif()
