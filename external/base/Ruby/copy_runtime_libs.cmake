# Run with cmake -P, by the install step of the Ruby adapter. Copies the shared
# libraries Ruby's extensions link out of the dependencies prefix and next to
# libruby, where their $ORIGIN RUNPATH finds them. Symlinks are followed to the
# versioned file, and copied under both names.
#
#   cmake -DDEPS=<prefix> -DDEST=<libdir> -P copy_runtime_libs.cmake
foreach(_name ssl crypto ffi)
  file(GLOB _libs ${DEPS}/lib/lib${_name}.so*)
  if(NOT _libs)
    message(FATAL_ERROR "No lib${_name}.so* in ${DEPS}/lib")
  endif()
  file(
    COPY ${_libs}
    DESTINATION ${DEST}
    FOLLOW_SYMLINK_CHAIN
  )
endforeach()
