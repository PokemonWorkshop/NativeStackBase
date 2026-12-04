# Every cmake/deps/**/*.cmake includes DeclareNativeDependency.cmake, so it is included
# several times per configure - something no other case exercises, because the harness
# includes it once.
#
# That matters because nd_get_dependency_mode() is a wrapper around the internal
# _nd_get_dependency_mode(). Redefining a function CMake already knows makes the previous
# definition available under the same name with an underscore prefixed, so a second pass over
# the public file would rebind _nd_get_dependency_mode() from the lookup to the wrapper, and
# the wrapper would recurse into itself until CMake stopped it at depth 1000.
include(DeclareNativeDependency)
include(DeclareNativeDependency)
include(DeclareNativeDependency)

declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

nd_get_dependency_mode(NdFakeBinDep _mode)
if(NOT _mode STREQUAL "bin_path")
  message(FATAL_ERROR "REINCLUDE: mode reported as '${_mode}'")
endif()
message(STATUS "REINCLUDE: MODE REPORTED: ${_mode}")
