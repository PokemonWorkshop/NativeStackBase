# sysroot is not redirected, so there is no config file to hang an -extra.cmake off, and the
# find module that answers is required to set these variables itself - see
# cmake/modules/README.md. The call must therefore be a quiet no-op rather than an error:
# the same cmake/deps/base/<dep>.cmake serves every mode, and writing the branch out there
# per mode is what this helper exists to avoid.
list(APPEND CMAKE_PREFIX_PATH "${ND_FIXTURES_DIR}/sysrootpkg")

declare_default_native_dependency(NdFakeDep MODE sysroot)

nd_redirect_find_package_legacy(NdFakeDep TARGETS NdFakeDep::NdFakeDep)

file(GLOB _written "${CMAKE_FIND_PACKAGE_REDIRECTS_DIR}/*")
if(_written)
  message(FATAL_ERROR "LEGACY: files were written for sysroot: ${_written}")
endif()
message(STATUS "LEGACY: SYSROOT SKIPPED")
