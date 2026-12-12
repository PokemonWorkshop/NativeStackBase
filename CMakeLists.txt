cmake_minimum_required(VERSION 3.28)
project(NativeStackBase)

option(ND_HELPER_TEST_SUITE "Enable the CMake helper test suite" OFF)

list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/cmake/helpers)
set(_NATIVE_STACK_BASE_DIR
    ${CMAKE_CURRENT_LIST_DIR}
    CACHE PATH "Native Stack Base Directory"
)

# ##############################################################################
# find_package modules for each platform
# ##############################################################################
if(SWITCH)
  list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/cmake/modules/switch)
elseif(WIN32)
  list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/cmake/modules/win32)
endif()

# ##############################################################################
# Define helpers
# ##############################################################################
include(DeclareNativeDependency)

# ##############################################################################
# Relocatable install
#
# The variables are directory-scoped, so this call only covers the targets created here and below.
# ##############################################################################
nd_make_install_rpath_relocatable()

# ##############################################################################
# User overrides - Look for the ND_OVERRIDE_FILE and load the overrides if provided
#
# Must run before any external/base/** file is included, so that every dependency
# declaration can see the overrides. Nothing is fetched here.
# ##############################################################################
nd_load_override_file()

# ##############################################################################
# Tests
# ##############################################################################
if(ND_HELPER_TEST_SUITE)
  enable_testing()
  add_subdirectory(tests)
endif()
