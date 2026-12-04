# The redirect is written as <lowercase>-config.cmake rather than <Name>Config.cmake because
# config mode matches that form by lowercasing whatever name the caller asked for. One file
# therefore answers every capitalisation - which is the whole reason this works for external
# projects, whose spelling we do not control. NativeStackBase itself declares 'freetype'
# while SFML asks for 'Freetype'.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

find_package(NDFAKEBINDEP REQUIRED)
if(NOT NDFAKEBINDEP_CONFIG MATCHES "pkgRedirects")
  message(
    FATAL_ERROR
      "REDIRECT: screaming case resolved from '${NDFAKEBINDEP_CONFIG}'"
  )
endif()

find_package(ndfakebindep REQUIRED)
if(NOT ndfakebindep_CONFIG MATCHES "pkgRedirects")
  message(
    FATAL_ERROR "REDIRECT: lower case resolved from '${ndfakebindep_CONFIG}'"
  )
endif()

message(STATUS "REDIRECT: ANY CASE RESOLVED")
