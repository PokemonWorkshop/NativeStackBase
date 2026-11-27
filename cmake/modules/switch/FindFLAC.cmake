include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

# pkg-config supplies hints and the version only; see FindVORBIS.cmake for why
# the resolution still goes through find_library().
find_package(PkgConfig QUIET)
if(PKG_CONFIG_FOUND)
  pkg_check_modules(PC_FLAC QUIET flac)
endif()

find_path(
  FLAC_INCLUDE_DIR
  NAMES FLAC/all.h
  HINTS ${PC_FLAC_INCLUDE_DIRS}
  PATH_SUFFIXES include
)

# libFLAC.a only: portlibs also ships libFLAC++.a, which SFML does not use.
find_library(
  FLAC_LIBRARY
  NAMES libFLAC.a
  HINTS ${PC_FLAC_LIBRARY_DIRS}
  PATH_SUFFIXES lib
)

# flac.pc declares "Requires.private: ogg", which a static link has to honour.
# Resolved here rather than through switch::ogg so that this module does not
# depend on FindVORBIS having run.
find_library(
  FLAC_ogg_LIBRARY
  NAMES libogg.a
  HINTS ${PC_FLAC_LIBRARY_DIRS}
  PATH_SUFFIXES lib
)

set(FLAC_INCLUDE_DIRS ${FLAC_INCLUDE_DIR})
set(FLAC_LIBRARIES ${FLAC_LIBRARY} ${FLAC_ogg_LIBRARY})

find_package_handle_standard_args(
  FLAC
  REQUIRED_VARS FLAC_INCLUDE_DIR FLAC_LIBRARY FLAC_ogg_LIBRARY
  VERSION_VAR PC_FLAC_VERSION
)

mark_as_advanced(FLAC_INCLUDE_DIR FLAC_LIBRARY FLAC_ogg_LIBRARY)

if(FLAC_FOUND)
  add_library(switch::flac STATIC IMPORTED GLOBAL)
  add_library(FLAC::FLAC ALIAS switch::flac)
  set_target_properties(
    switch::flac
    PROPERTIES IMPORTED_LOCATION "${FLAC_LIBRARY}"
               INTERFACE_INCLUDE_DIRECTORIES "${FLAC_INCLUDE_DIR}"
               INTERFACE_LINK_LIBRARIES "${FLAC_ogg_LIBRARY};m"
  )
endif()
