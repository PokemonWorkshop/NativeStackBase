# The three variables the macro states rather than leaves to their defaults. An install must
# not depend on a default it never declares - and CMAKE_INSTALL_RPATH_USE_LINK_PATH in
# particular is the one that would put absolute build-system paths into installed binaries.
#
# Set to ON first, so the case asserts that the macro settles them rather than that it happens
# to agree with the default. Two of the three already default to a false value - CMake caches
# CMAKE_SKIP_INSTALL_RPATH as NO itself - so a case that only read them back would pass just
# as well with the assignments deleted.
#
# Forcing them is the intended behaviour: a tree that wants USE_LINK_PATH does not call this.
set(CMAKE_INSTALL_RPATH_USE_LINK_PATH ON)
set(CMAKE_BUILD_WITH_INSTALL_RPATH ON)
set(CMAKE_SKIP_INSTALL_RPATH ON)

nd_make_install_rpath_relocatable()

foreach(_var IN ITEMS CMAKE_INSTALL_RPATH_USE_LINK_PATH
                      CMAKE_BUILD_WITH_INSTALL_RPATH CMAKE_SKIP_INSTALL_RPATH
)
  if(NOT DEFINED ${_var})
    message(FATAL_ERROR "DEFAULTS: ${_var} was left unset")
  endif()
  if(${_var})
    message(
      FATAL_ERROR "DEFAULTS: ${_var} is '${${_var}}', expected a false value"
    )
  endif()
endforeach()
message(STATUS "DEFAULTS: ALL THREE STATED OFF")
