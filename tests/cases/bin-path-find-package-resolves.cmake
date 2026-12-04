# The point of the redirect: an external project in the tree calls find_package() itself,
# and must reach the dependency this project declared rather than searching for it.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

find_package(NdFakeBinDep REQUIRED)

# <Pkg>_CONFIG holds the full path of the config file that answered, so it says which of the
# three search stages resolved the call.
if(NOT NdFakeBinDep_CONFIG MATCHES "pkgRedirects")
  message(
    FATAL_ERROR
      "REDIRECT: resolved from '${NdFakeBinDep_CONFIG}', expected the redirects directory"
  )
endif()
message(STATUS "REDIRECT: RESOLVED VIA REDIRECT")
