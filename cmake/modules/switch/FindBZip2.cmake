include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

set(BZIP2_PATHS ${BZIP2} $ENV{BZIP2} ${DEVKITPRO}/portlibs/switch bz2)

find_path(
  BZIP2_INCLUDE_DIR
  NAMES bzlib.h
  PATHS ${BZIP2_PATHS}
  PATH_SUFFIXES include
)

find_library(
  BZIP2_LIBRARY
  NAMES libbz2.a
  PATHS ${BZIP2_PATHS}
  PATH_SUFFIXES lib
)

set(BZIP2_INCLUDE_DIRS ${BZIP2_INCLUDE_DIR})
set(BZIP2_LIBRARIES ${BZIP2_LIBRARY})

find_package_handle_standard_args(
  BZip2 DEFAULT_MSG BZIP2_INCLUDE_DIR BZIP2_LIBRARY
)
set(BZIP2_FOUND ${BZip2_FOUND})

mark_as_advanced(BZIP2_INCLUDE_DIR BZIP2_LIBRARY)

if(BZIP2_FOUND)
  set(BZIP2 ${BZIP2_INCLUDE_DIR}/..)

  add_library(switch::bz2 STATIC IMPORTED GLOBAL)
  add_library(BZip2::BZip2 ALIAS switch::bz2)
  set_target_properties(
    switch::bz2 PROPERTIES IMPORTED_LOCATION "${BZIP2_LIBRARY}"
                           INTERFACE_INCLUDE_DIRECTORIES "${BZIP2_INCLUDE_DIR}"
  )
endif()
