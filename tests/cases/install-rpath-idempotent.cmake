# Only the Apple branch mutates a variable instead of assigning one, and a macro has no scope
# of its own, so a second call in the same scope would append the linker flag twice. Every
# repo in the stack calls the macro, and a repo can be both top-level and a subdirectory, so
# that is not a hypothetical.
#
# APPLE is an ordinary variable that CMake sets at project() time, so the case can take that
# branch on any host. This is the only way the Apple half is exercised at all until someone
# runs the suite on macOS.
set(APPLE TRUE)

nd_make_install_rpath_relocatable()
nd_make_install_rpath_relocatable()

foreach(_var IN ITEMS CMAKE_SHARED_LINKER_FLAGS CMAKE_MODULE_LINKER_FLAGS
                      CMAKE_EXE_LINKER_FLAGS
)
  string(REGEX MATCHALL "headerpad_max_install_names" _hits "${${_var}}")
  list(LENGTH _hits _count)
  if(NOT _count EQUAL 1)
    message(
      FATAL_ERROR
        "IDEMPOTENT: ${_var} carries the flag ${_count} times: ${${_var}}"
    )
  endif()
endforeach()
message(STATUS "IDEMPOTENT: FLAG APPENDED ONCE")
