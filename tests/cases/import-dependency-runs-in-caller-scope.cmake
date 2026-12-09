# A declaration file sets variables for the tree it is adding to. The import has to
# be a macro for them to reach it: made a function, the include() below would still
# print and still provision the dependency, and only the variables would be lost -
# silently, and in the one place that decides whether a dependency builds shared.
nd_import_dependency(demoimport)

if(NOT ND_IMPORT_DEMO_VAR STREQUAL "reached")
  message(
    FATAL_ERROR
      "IMPORT: the declaration file's variable did not reach the caller, got '${ND_IMPORT_DEMO_VAR}'"
  )
endif()
message(STATUS "IMPORT: VARIABLE REACHED CALLER")
