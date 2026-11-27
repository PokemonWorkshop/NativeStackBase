include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

set(EGL_PATHS ${EGL} $ENV{EGL} ${DEVKITPRO}/portlibs/switch egl)

find_path(
  EGL_INCLUDE_DIR
  NAMES EGL/egl.h
  PATHS ${EGL_PATHS}
  PATH_SUFFIXES include
)

find_library(
  EGL_LIBRARY
  NAMES libEGL.a
  PATHS ${EGL_PATHS}
  PATH_SUFFIXES lib
)

set(EGL_INCLUDE_DIRS ${EGL_INCLUDE_DIR})
set(EGL_LIBRARIES ${EGL_LIBRARY})

find_package_handle_standard_args(EGL DEFAULT_MSG EGL_INCLUDE_DIR EGL_LIBRARY)

mark_as_advanced(EGL_INCLUDE_DIR EGL_LIBRARY)

if(EGL_FOUND)
  set(EGL ${EGL_INCLUDE_DIR}/..)

  add_library(switch::egl STATIC IMPORTED GLOBAL)
  add_library(EGL::EGL ALIAS switch::egl)
  set_target_properties(
    switch::egl PROPERTIES IMPORTED_LOCATION "${EGL_LIBRARY}"
                           INTERFACE_INCLUDE_DIRECTORIES "${EGL_INCLUDE_DIR}"
  )
endif()
