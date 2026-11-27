cmake_minimum_required(VERSION 3.28)
project(NativeStackBase)

list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/cmake
     ${CMAKE_CURRENT_LIST_DIR}/cmake/helpers
)
set(_NATIVE_STACK_BASE_DIR
    ${CMAKE_CURRENT_LIST_DIR}
    CACHE PATH "Native Stack Base Directory"
)

# ##############################################################################
# find_package modules for each platform
# ##############################################################################
if(SWITCH)
  list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/cmake/modules/switch)
endif()

# ##############################################################################
# Define helpers
# ##############################################################################
include(DeclareNativeDependency)

# ##############################################################################
# Tests
# ##############################################################################
option(HELPER_TEST_SUITE "Enable the CMake helper test suite" OFF)

if(HELPER_TEST_SUITE)
  enable_testing()
  add_subdirectory(tests)
endif()
