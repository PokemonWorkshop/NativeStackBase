include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

set(OPENGL_PATHS ${OPENGL} $ENV{OPENGL} ${DEVKITPRO}/portlibs/switch opengl)

find_path(
  OPENGL_INCLUDE_DIR
  NAMES GL/gl.h
  PATHS ${OPENGL_PATHS}
  PATH_SUFFIXES include
)

find_library(
  OPENGL_egl_LIBRARY
  NAMES libEGL.a
  PATHS ${OPENGL_PATHS}
  PATH_SUFFIXES lib
)

# Switch exposes a single EGL-backed implementation, so the desktop GL and EGL
# contracts resolve to the same library, as devkitPro's own OpenGLConfig does.
set(OPENGL_gl_LIBRARY ${OPENGL_egl_LIBRARY})
set(OPENGL_opengl_LIBRARY ${OPENGL_egl_LIBRARY})
set(OPENGL_INCLUDE_DIRS ${OPENGL_INCLUDE_DIR})
set(OPENGL_LIBRARIES ${OPENGL_egl_LIBRARY})

find_package_handle_standard_args(
  OpenGL DEFAULT_MSG OPENGL_INCLUDE_DIR OPENGL_egl_LIBRARY
)
set(OPENGL_FOUND ${OpenGL_FOUND})

mark_as_advanced(OPENGL_INCLUDE_DIR OPENGL_egl_LIBRARY)

if(OPENGL_FOUND)
  set(OPENGL ${OPENGL_INCLUDE_DIR}/..)

  add_library(switch::libgl STATIC IMPORTED GLOBAL)
  add_library(OpenGL::GL ALIAS switch::libgl)
  add_library(OpenGL::EGL ALIAS switch::libgl)
  set_target_properties(
    switch::libgl
    PROPERTIES IMPORTED_LOCATION "${OPENGL_egl_LIBRARY}"
               INTERFACE_INCLUDE_DIRECTORIES "${OPENGL_INCLUDE_DIR}"
  )
endif()
