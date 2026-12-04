# Same for the downloaded prebuilt. bin_url declares its FetchContent content under the name
# '<dep>_bin', so FetchContent's own OVERRIDE_FIND_PACKAGE could not have written a usable
# redirect for '<dep>' even if it had been asked to.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_url
  BIN_URL "${ND_BIN_ARCHIVE}"
  BIN_HASH "${ND_BIN_HASH}"
)

find_package(NdFakeBinDep REQUIRED)

if(NOT NdFakeBinDep_CONFIG MATCHES "pkgRedirects")
  message(
    FATAL_ERROR
      "REDIRECT: resolved from '${NdFakeBinDep_CONFIG}', expected the redirects directory"
  )
endif()
message(STATUS "REDIRECT: RESOLVED VIA REDIRECT")
