# The run-time search path a target gets on install. Two entries, because one value cannot
# serve both halves of an install tree: a shared library in lib/ finds its siblings beside
# itself, an executable in bin/ has to look one directory up.
nd_make_install_rpath_relocatable()

if(APPLE)
  set(_expected "@loader_path;@loader_path/../lib")
elseif(WIN32)
  set(_expected "")
else()
  set(_expected "$ORIGIN;$ORIGIN/../lib")
endif()

if(NOT CMAKE_INSTALL_RPATH STREQUAL _expected)
  message(
    FATAL_ERROR "RPATH: expected '${_expected}', got '${CMAKE_INSTALL_RPATH}'"
  )
endif()
message(STATUS "RPATH: SET TO ${CMAKE_INSTALL_RPATH}")
