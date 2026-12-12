include(FindPackageHandleStandardArgs)

# Find libffi in an MSYS2 mingw32 prefix.
#
# The MSYS2 package ships ffi.h and ffitarget.h, libffi.a, the import library
# libffi.dll.a and the DLL, and a pkg-config file. It ships no CMake config, so
# this module is what answers find_package(libffi) in `sysroot` mode on Windows.
#
# Result variables:
#   libffi_FOUND
#   libffi_INCLUDE_DIRS
#   libffi_LIBRARIES    - the libffi::libffi target
#
# Targets:
#   libffi::libffi      - shared (import library) or static, following
#                         BUILD_SHARED_LIBS, with CMake's meaning for an
#                         undefined value: static
#
# No define is needed for the static library: ffi.h only declares its functions
# dllimport for MSVC, and this is MinGW.

if(NOT WIN32)
  message(
    FATAL_ERROR
      "This find module is for the MSYS2 libffi package, on Windows only."
  )
endif()

find_path(libffi_INCLUDE_DIR ffi.h)

if(BUILD_SHARED_LIBS)
  find_library(libffi_IMPORT_LIBRARY NAMES libffi.dll.a ffi)
  # The DLL carries the library's soname major, libffi-8.dll for 3.8.0
  find_program(libffi_DLL NAMES libffi-8.dll)
  set(_libffi_required libffi_INCLUDE_DIR libffi_IMPORT_LIBRARY libffi_DLL)
else()
  find_library(libffi_STATIC_LIBRARY NAMES libffi.a)
  set(_libffi_required libffi_INCLUDE_DIR libffi_STATIC_LIBRARY)
endif()

find_package_handle_standard_args(libffi REQUIRED_VARS ${_libffi_required})
mark_as_advanced(
  libffi_INCLUDE_DIR libffi_IMPORT_LIBRARY libffi_DLL libffi_STATIC_LIBRARY
)

if(libffi_FOUND AND NOT TARGET libffi::libffi)
  if(BUILD_SHARED_LIBS)
    add_library(libffi::libffi SHARED IMPORTED GLOBAL)
    set_target_properties(
      libffi::libffi PROPERTIES IMPORTED_LOCATION "${libffi_DLL}"
                                IMPORTED_IMPLIB "${libffi_IMPORT_LIBRARY}"
    )
  else()
    add_library(libffi::libffi STATIC IMPORTED GLOBAL)
    set_target_properties(
      libffi::libffi PROPERTIES IMPORTED_LOCATION "${libffi_STATIC_LIBRARY}"
    )
  endif()
  target_include_directories(libffi::libffi INTERFACE "${libffi_INCLUDE_DIR}")
endif()

set(libffi_INCLUDE_DIRS "${libffi_INCLUDE_DIR}")
set(libffi_LIBRARIES libffi::libffi)
