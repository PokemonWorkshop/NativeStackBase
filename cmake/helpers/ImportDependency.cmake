include_guard(GLOBAL)

# ##############################################################################
# Importing dependency declarations
#
# A dependency is declared in a file of its own and provisioned by including that
# file. These two macros are the only supported way to pull one in:
#
#   nd_import_base_dependency(<name>) -> <base>/external/base/<name>.cmake
#   nd_import_dependency(<name>)      -> <project>/external/<name>.cmake
#
# Note:
# The goal of having these macros and not plain include is double
# - avoid CMAKE_MODULE_PATH conflicts.
# - make it explicit for non cmake-user we are importing a dependency
# ##############################################################################

# nd_import_base_dependency(<name>)
#
# Include the declaration of a base dependency, <base>/external/base/<name>.cmake
# A base dependecy is only to be defined in the NativeStackBase repository.
#
# <name> is case-sensitive and must match the file name, which matches the name the
# dependency is declared under.
#
# A base dependency that needs an adapter or a patch series keeps them beside its
# declaration, in external/base/<name>/, and the declaration is what names them -
# never the project importing it:
#
#   # external/base/foo.cmake
#   declare_default_native_dependency(
#     foo MODE cmake_adapter
#     SCRIPT ${CMAKE_CURRENT_LIST_DIR}/foo/adapter.cmake
#   )
#
# Usage:
# nd_import_base_dependency(foo)
macro(nd_import_base_dependency _nd_base_dep_name)
  if(NOT "${ARGN}" STREQUAL "")
    message(
      FATAL_ERROR
        "nd_import_base_dependency(${_nd_base_dep_name}): expected exactly one dependency name, got extra arguments: ${ARGN}"
    )
  endif()
  if(NOT _NATIVE_STACK_BASE_DIR)
    message(
      FATAL_ERROR
        "nd_import_base_dependency(${_nd_base_dep_name}): _NATIVE_STACK_BASE_DIR is not set. NativeStackBase has to be added to the build before a base dependency can be imported."
    )
  endif()
  if(NOT EXISTS
     "${_NATIVE_STACK_BASE_DIR}/external/base/${_nd_base_dep_name}.cmake"
  )
    file(GLOB _nd_base_dep_available
         "${_NATIVE_STACK_BASE_DIR}/external/base/*.cmake"
    )
    list(TRANSFORM _nd_base_dep_available REPLACE "^.*/([^/]+)\\.cmake$" "\\1")
    message(
      FATAL_ERROR
        "nd_import_base_dependency(${_nd_base_dep_name}): no such base dependency. Expected ${_NATIVE_STACK_BASE_DIR}/external/base/${_nd_base_dep_name}.cmake. Declared base dependencies (case-sensitive): ${_nd_base_dep_available}"
    )
  endif()
  include("${_NATIVE_STACK_BASE_DIR}/external/base/${_nd_base_dep_name}.cmake")
endmacro()

# nd_import_dependency(<name>)
#
# Include the declaration of a dependency owned by the current project,
# <project>/external/<name>.cmake, where <project> is PROJECT_SOURCE_DIR - the
# source directory of the nearest enclosing project() call, not the top of the
# build.
#
# Usage:
# nd_import_dependency(bar)
macro(nd_import_dependency _nd_dep_name)
  if(NOT "${ARGN}" STREQUAL "")
    message(
      FATAL_ERROR
        "nd_import_dependency(${_nd_dep_name}): expected exactly one dependency name, got extra arguments: ${ARGN}"
    )
  endif()
  if(NOT PROJECT_SOURCE_DIR)
    message(
      FATAL_ERROR
        "nd_import_dependency(${_nd_dep_name}): no enclosing project(). Call project() before importing a dependency."
    )
  endif()
  if(NOT EXISTS "${PROJECT_SOURCE_DIR}/external/${_nd_dep_name}.cmake")
    file(GLOB _nd_dep_available "${PROJECT_SOURCE_DIR}/external/*.cmake")
    list(TRANSFORM _nd_dep_available REPLACE "^.*/([^/]+)\\.cmake$" "\\1")
    message(
      FATAL_ERROR
        "nd_import_dependency(${_nd_dep_name}): no such dependency in ${PROJECT_NAME}. Expected ${PROJECT_SOURCE_DIR}/external/${_nd_dep_name}.cmake. Declared dependencies (case-sensitive): ${_nd_dep_available}"
    )
  endif()
  include("${PROJECT_SOURCE_DIR}/external/${_nd_dep_name}.cmake")
endmacro()
