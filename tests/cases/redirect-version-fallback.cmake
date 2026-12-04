# When the prebuilt package ships no version file there is nothing to report, and the
# redirect falls back to accepting any requested version - the same thing FetchContent does.
# Pinned so the fallback stays a deliberate choice rather than an accident.
declare_default_native_dependency(
  NdNoVerDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg-nover"
)

if(NdNoVerDep_VERSION)
  message(
    FATAL_ERROR "FALLBACK: fixture reported a version '${NdNoVerDep_VERSION}'"
  )
endif()

find_package(NdNoVerDep 99.0 QUIET)
if(NOT NdNoVerDep_FOUND)
  message(FATAL_ERROR "FALLBACK: 99.0 was refused by a package with no version")
endif()

message(STATUS "FALLBACK: ANY VERSION ACCEPTED")
