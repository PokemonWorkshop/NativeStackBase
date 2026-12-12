include(FindPackageHandleStandardArgs)

# Find libyaml in an MSYS2 mingw32 prefix.
#
# The MSYS2 package ships yaml.h, libyaml.a, the import library libyaml.dll.a
# and the DLL, and a pkg-config file. It ships no CMake config, so this module
# is what answers find_package(yaml) in `sysroot` mode on Windows.
#
# Result variables, the ones libyaml's own CMake package sets:
#   yaml_FOUND
#   yaml_INCLUDE_DIRS
#   yaml_LIBRARIES      - the yaml target
#
# Targets:
#   yaml                - shared (import library) or static, following
#                         BUILD_SHARED_LIBS, with CMake's meaning for an
#                         undefined value: static

if(NOT WIN32)
  message(
    FATAL_ERROR
      "This find module is for the MSYS2 libyaml package, on Windows only."
  )
endif()

find_path(yaml_INCLUDE_DIR yaml.h)

if(BUILD_SHARED_LIBS)
  find_library(yaml_IMPORT_LIBRARY NAMES libyaml.dll.a yaml)
  # The DLL carries the library's soname version, libyaml-0-2.dll for 0.2.5
  find_program(yaml_DLL NAMES libyaml-0-2.dll)
  set(_yaml_required yaml_INCLUDE_DIR yaml_IMPORT_LIBRARY yaml_DLL)
else()
  find_library(yaml_STATIC_LIBRARY NAMES libyaml.a)
  set(_yaml_required yaml_INCLUDE_DIR yaml_STATIC_LIBRARY)
endif()

find_package_handle_standard_args(yaml REQUIRED_VARS ${_yaml_required})
mark_as_advanced(
  yaml_INCLUDE_DIR yaml_IMPORT_LIBRARY yaml_DLL yaml_STATIC_LIBRARY
)

if(yaml_FOUND AND NOT TARGET yaml)
  if(BUILD_SHARED_LIBS)
    add_library(yaml SHARED IMPORTED GLOBAL)
    set_target_properties(
      yaml PROPERTIES IMPORTED_LOCATION "${yaml_DLL}" IMPORTED_IMPLIB
                                                      "${yaml_IMPORT_LIBRARY}"
    )
  else()
    add_library(yaml STATIC IMPORTED GLOBAL)
    set_target_properties(
      yaml PROPERTIES IMPORTED_LOCATION "${yaml_STATIC_LIBRARY}"
    )
    # yaml.h otherwise declares its functions dllimport
    target_compile_definitions(yaml INTERFACE YAML_DECLARE_STATIC)
  endif()
  target_include_directories(yaml INTERFACE "${yaml_INCLUDE_DIR}")
endif()

set(yaml_INCLUDE_DIRS "${yaml_INCLUDE_DIR}")
set(yaml_LIBRARIES yaml)
