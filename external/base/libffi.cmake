include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# libffi
#
# Targets exposed by this dependency:
#   libffi::libffi
#
# libffi has no CMake package of its own, so there is no upstream name. This is
# the one Conan publishes.
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package, through cmake/modules/win32/Findlibffi.cmake. The
  # package ships a pkg-config file and no CMake config.
  declare_default_native_dependency(libffi MODE sysroot)
elseif(LINUX)
  # Build from source
  declare_default_native_dependency(
    libffi
    MODE cmake_adapter
    SCRIPT ${CMAKE_CURRENT_LIST_DIR}/libffi/adapter_linux.cmake
  )
elseif(SWITCH)
  # The devkitPro portlibs ship no libffi, and nothing on the Switch uses it yet
  message(FATAL_ERROR "libffi is not provided on the Switch")
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
