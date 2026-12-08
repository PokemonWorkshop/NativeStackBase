include_guard(GLOBAL)

# Making an installed tree relocatable.

# nd_make_install_rpath_relocatable()
#
# Set relocatable install RPATH for this directory and its targets. To be called in the top-level
# CMakeLists.txt of a project, before defing any dependencies or targets
#
# Usage:
# nd_make_install_rpath_relocatable()
#
# Set both binary and library RPATHs to be relocatable. Binary RPATH is set as relative to the
# binary location to find libraries.
#
# This is a macro on purpose. CMAKE_INSTALL_RPATH is read when a target is *created*, to
# initialise that target's INSTALL_RPATH property, so the value has to live in the caller's
# directory scope. A function would set it in its own scope and it would be gone on return.
#
macro(nd_make_install_rpath_relocatable)
  # The values only reach targets created after this point, and a target created before it
  # would silently get nothing. Name them rather than let that pass.
  get_property(
    _nd_rpath_existing_targets
    DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
    PROPERTY BUILDSYSTEM_TARGETS
  )
  if(_nd_rpath_existing_targets)
    message(
      AUTHOR_WARNING
        "nd_make_install_rpath_relocatable() was called after these targets were created, so "
        "they keep a non-relocatable run-time search path: "
        "${_nd_rpath_existing_targets}. Call it before the first target."
    )
  endif()
  unset(_nd_rpath_existing_targets)

  if(APPLE)
    set(CMAKE_INSTALL_RPATH "@loader_path;@loader_path/../lib")
    # The id a dependent records for this library, rather than a build-tree path.
    set(CMAKE_INSTALL_NAME_DIR "@rpath")
    set(CMAKE_MACOSX_RPATH ON)

    # Reserve Mach-O header room so install_name_tool can later replace a path with a longer
    # one in place. PokemonSDKBinaries' macos/arm64/mach_o.py rewrites every dependency this
    # way, and macos/arm64/build.sh:24 passes the same flag by hand today.
    #
    # Guarded: this is a macro, so a second call in the same scope would otherwise append the
    # flag twice.
    foreach(_nd_rpath_flag_var IN
            ITEMS CMAKE_SHARED_LINKER_FLAGS CMAKE_MODULE_LINKER_FLAGS
                  CMAKE_EXE_LINKER_FLAGS
    )
      if(NOT "${${_nd_rpath_flag_var}}" MATCHES "headerpad_max_install_names")
        string(APPEND ${_nd_rpath_flag_var} " -Wl,-headerpad_max_install_names")
      endif()
    endforeach()
    unset(_nd_rpath_flag_var)
  elseif(WIN32)
    # PE has no run-time search path. A DLL is found beside the loading binary or through the
    # process search order, so the install layout carries this instead.
  else()
    set(CMAKE_INSTALL_RPATH "$ORIGIN;$ORIGIN/../lib")
  endif()

  # USE_LINK_PATH would "append to the runtime search path (rpath) of installed binaries any
  # directories outside the project that are in the linker search path" - absolute build
  # paths, in the installed binary.
  set(CMAKE_INSTALL_RPATH_USE_LINK_PATH OFF)
  # OFF keeps the build tree linked with a build-tree search path, so it stays runnable while
  # CMake rewrites the path at install time. Installing the dependencies later also needs it:
  # file(GET_RUNTIME_DEPENDENCIES) walks the *build-tree* files and resolves them through
  # their own RPATH.
  set(CMAKE_BUILD_WITH_INSTALL_RPATH OFF)
  set(CMAKE_SKIP_INSTALL_RPATH OFF)
endmacro()
