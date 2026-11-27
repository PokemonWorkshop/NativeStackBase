include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

set(OPENAL_PATHS ${OPENAL} $ENV{OPENAL} ${DEVKITPRO}/portlibs/switch openal)

find_path(
  OPENAL_INCLUDE_DIR
  NAMES al.h
  PATHS ${OPENAL_PATHS}
  PATH_SUFFIXES include/AL include
)

find_library(
  OPENAL_LIBRARY
  NAMES libopenal.a
  PATHS ${OPENAL_PATHS}
  PATH_SUFFIXES lib
)

set(OPENAL_INCLUDE_DIRS ${OPENAL_INCLUDE_DIR})
set(OPENAL_LIBRARIES ${OPENAL_LIBRARY})

find_package_handle_standard_args(
  OpenAL DEFAULT_MSG OPENAL_INCLUDE_DIR OPENAL_LIBRARY
)
set(OPENAL_FOUND ${OpenAL_FOUND})

mark_as_advanced(OPENAL_INCLUDE_DIR OPENAL_LIBRARY)

if(OPENAL_FOUND)
  set(OPENAL ${OPENAL_INCLUDE_DIR}/..)

  add_library(switch::openal STATIC IMPORTED GLOBAL)
  add_library(OpenAL::OpenAL ALIAS switch::openal)
  set_target_properties(
    switch::openal
    PROPERTIES IMPORTED_LOCATION "${OPENAL_LIBRARY}"
               INTERFACE_INCLUDE_DIRECTORIES "${OPENAL_INCLUDE_DIR}"
  )
endif()
