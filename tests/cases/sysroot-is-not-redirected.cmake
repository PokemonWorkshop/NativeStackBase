# sysroot mode must NOT be redirected. Its contract is to use whatever the system provides,
# which includes the find modules under cmake/modules/ - and those are required to set legacy
# variables as well as targets. A redirect outranks module mode, so writing one here would
# stop them running and silently drop the variables they supply.
list(APPEND CMAKE_PREFIX_PATH "${ND_FIXTURES_DIR}/sysrootpkg")

declare_default_native_dependency(NdFakeDep MODE sysroot)

file(GLOB _redirects "${CMAKE_FIND_PACKAGE_REDIRECTS_DIR}/*")
if(_redirects)
  message(FATAL_ERROR "SYSROOT: redirect files were written: ${_redirects}")
endif()
message(STATUS "SYSROOT: NOT REDIRECTED")
