# external/ is read from the root of the repository, not from whichever directory
# the import happens in - a repository splits its targets over subdirectories but
# keeps one external/. CMAKE_CURRENT_SOURCE_DIR is shadowed here to stand in for
# being called from a subdirectory, which the LANGUAGES NONE harness has none of.
set(CMAKE_CURRENT_SOURCE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/cases)

nd_import_dependency(demoimport)
