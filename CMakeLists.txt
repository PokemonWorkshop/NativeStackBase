cmake_minimum_required(VERSION 3.28)
project(NativeStackBase)

option(ND_HELPER_TEST_SUITE "Enable the CMake helper test suite" OFF)
option(ND_USE_SYSTEM_RUBY
       "Use the Ruby installed on the build machine instead of building one"
       OFF
)

# What the caller had, before this file adds to it
set(_nd_module_path_before ${CMAKE_MODULE_PATH})
list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/cmake/helpers)
set(_NATIVE_STACK_BASE_DIR
    ${CMAKE_CURRENT_LIST_DIR}
    CACHE PATH "Native Stack Base Directory"
)

# ##############################################################################
# find_package modules for each platform
# ##############################################################################
set(_nd_module_dirs)
if(SWITCH)
  list(APPEND _nd_module_dirs ${CMAKE_CURRENT_LIST_DIR}/cmake/modules/switch)
elseif(WIN32)
  list(APPEND _nd_module_dirs ${CMAKE_CURRENT_LIST_DIR}/cmake/modules/win32)
endif()
# After the platform directories, so that a platform module wins over a common one
list(APPEND _nd_module_dirs ${CMAKE_CURRENT_LIST_DIR}/cmake/modules/common)

list(APPEND CMAKE_MODULE_PATH ${_nd_module_dirs})
# The modules answer the sysroot declarations, which are made from the projects
# adding NativeStackBase, not only from here. This assumes NativeStackBase is added
# by the top project directly: the directory that adds it, and the ones it adds
# afterwards, get them.
if(NOT PROJECT_IS_TOP_LEVEL)
  set(CMAKE_MODULE_PATH
      ${_nd_module_path_before} ${_nd_module_dirs}
      PARENT_SCOPE
  )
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
