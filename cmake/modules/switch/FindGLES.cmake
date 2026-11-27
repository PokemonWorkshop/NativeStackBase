include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

set(GLES_PATHS ${GLES} $ENV{GLES} ${DEVKITPRO}/portlibs/switch gles)

find_path(
  GLES_INCLUDE_DIR
  NAMES GLES2/gl2.h
  PATHS ${GLES_PATHS}
  PATH_SUFFIXES include
)

find_library(
  GLES_LIBRARY
  NAMES libGLESv2.a
  PATHS ${GLES_PATHS}
  PATH_SUFFIXES lib
)

set(GLES_INCLUDE_DIRS ${GLES_INCLUDE_DIR})
set(GLES_LIBRARIES ${GLES_LIBRARY})

find_package_handle_standard_args(
  GLES DEFAULT_MSG GLES_INCLUDE_DIR GLES_LIBRARY
)

mark_as_advanced(GLES_INCLUDE_DIR GLES_LIBRARY)

if(GLES_FOUND)
  set(GLES ${GLES_INCLUDE_DIR}/..)

  add_library(switch::gles STATIC IMPORTED GLOBAL)
  add_library(OpenGL::GLES2 ALIAS switch::gles)
  set_target_properties(
    switch::gles PROPERTIES IMPORTED_LOCATION "${GLES_LIBRARY}"
                            INTERFACE_INCLUDE_DIRECTORIES "${GLES_INCLUDE_DIR}"
  )
endif()
