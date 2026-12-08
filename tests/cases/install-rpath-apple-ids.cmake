# On Apple a dependent records the path its dependency reports as its own id, so a library
# built without CMAKE_INSTALL_NAME_DIR hands out a build-tree path and every dependent is
# pinned to this machine. @rpath defers that to the loader, which is what makes the
# @loader_path entries do anything at all.
#
# Same trick as install-rpath-idempotent: APPLE is an ordinary variable, so the branch can be
# taken on any host. Written from the documented behaviour, not from a real macOS run.
set(APPLE TRUE)

nd_make_install_rpath_relocatable()

if(NOT CMAKE_INSTALL_NAME_DIR STREQUAL "@rpath")
  message(FATAL_ERROR "APPLE: install name dir is '${CMAKE_INSTALL_NAME_DIR}'")
endif()
if(NOT CMAKE_MACOSX_RPATH)
  message(FATAL_ERROR "APPLE: CMAKE_MACOSX_RPATH is '${CMAKE_MACOSX_RPATH}'")
endif()
message(STATUS "APPLE: IDS DEFERRED TO RPATH")
