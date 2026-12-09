# ##############################################################################
# SFML, desktop
#
# Brings SFML 2.6.2 into the source tree and wires it to the dependencies this
# repository provides.
#
# SFML 2.6 needs an adapter rather than a plain source mode for two reasons, both
# of which come from it predating usable CMake packages for its dependencies:
#
#   1. It does not consume dependency targets. sfml_find_package() calls
#      find_package(<Dep> REQUIRED) and then wraps the legacy <DEP>_LIBRARY and
#      <DEP>_INCLUDE_DIRS *variables* in an INTERFACE target of its own. Nothing
#      sets those variables for a dependency that was built in-tree, so they have
#      to be supplied here.
#   2. It exports its build tree unconditionally, which an in-tree dependency
#      cannot satisfy. See patches/series.
#
# ##############################################################################

set(_sfml_adapter_dir "${CMAKE_CURRENT_LIST_DIR}")

# ##############################################################################
# Dependencies
# ##############################################################################

# How much plumbing each dependency needs here, which is less than it looks:
#
#   OpenAL - nothing. Vanilla 2.6.2 takes it as the OpenAL::OpenAL target
#            (Audio/CMakeLists.txt:71 and :85), not through sfml_find_package(). Note the
#            SFML-opengl-es2 fork does route it through the legacy path, so a shared
#            declaration has to satisfy both.
#   Vorbis - nothing. It reads VORBIS_INCLUDE_DIRS / VORBIS_LIBRARIES (:72). Ogg folds
#            into VORBIS_LIBRARIES.
#   FLAC   - two bindings, FLAC_LIBRARY and FLAC_INCLUDE_DIR (:73), both internal names.
#   Freetype - one binding, FREETYPE_LIBRARY (Graphics/CMakeLists.txt:126). Its include side
#            reads the documented plural name.

# ##############################################################################
if(NOT TARGET Freetype::Freetype)
  message(
    FATAL_ERROR "SFML adapter requires Freetype::Freetype target to be defined"
  )
endif()

# find_package() execute the redirect if needed to populate legacy variables
find_package(freetype QUIET)
if(FREETYPE_LIBRARIES) # FREETYPE_LIBRARY must not be empty
  set(FREETYPE_LIBRARY "${FREETYPE_LIBRARIES}")
endif()

# ##############################################################################
if(NOT TARGET OpenAL::OpenAL)
  message(
    FATAL_ERROR "SFML adapter requires OpenAL::OpenAL target to be defined"
  )
endif()

find_package(flac QUIET)
if(FLAC_LIBRARIES) # FLAC_LIBRARY must not be empty
  set(FLAC_LIBRARY "${FLAC_LIBRARIES}")
  set(FLAC_INCLUDE_DIR "${FLAC_INCLUDE_DIRS}")
endif()

# ##############################################################################
# SFML
# ##############################################################################

# FetchContent only runs the patch step when it populates the source, so editing
# a patch has no effect until _deps/sfml-src is removed or cmake is re-run with
# --fresh.
include(PatchSeries)
nd_patch_series_command("${_sfml_adapter_dir}/patches" _sfml_patch_command)

# Relies on the patch above.
set(SFML_SKIP_BUILD_TREE_EXPORT ON)

# SFML asks for CMake 3.7.2, which CMake 4 refuses outright. Scoped to this
# subtree, like the options below.
set(CMAKE_POLICY_VERSION_MINIMUM 3.5)

# sfml_set_option() only assigns its own default when the variable is not already
# defined, so setting these here decides them without being overwritten.
#
# BUILD_SHARED_LIBS is deliberately not among them: shared versus static is a
# decision for the whole tree, not for SFML. Be aware that SFML does not merely
# read it - sfml_set_option() writes the value back with CACHE ... FORCE. If the
# top of the tree never defined it, SFML's own default of TRUE is what gets
# forced into the cache, for every target configured afterwards.
if(NOT DEFINED BUILD_SHARED_LIBS)
  message(
    FATAL_ERROR
      "If BUILD_SHARED_LIBS is not defined, you must define it before including the SFML adapter"
  )
endif()
set(SFML_BUILD_WINDOW ON)
set(SFML_BUILD_GRAPHICS ON)
set(SFML_BUILD_AUDIO ON)
set(SFML_BUILD_NETWORK OFF)
set(SFML_BUILD_EXAMPLES OFF)
set(SFML_BUILD_DOC OFF)
set(SFML_BUILD_TEST_SUITE OFF)
# Make sure WIN32 uses dependencies from the tree
# TODO: this also disables SFML's install(DIRECTORY extlibs/...) rules, which are gated on
# NOT SFML_USE_SYSTEM_DEPS (CMakeLists.txt:420-447).
# TODO: APPLE the option hard-errors if
# SFML_INSTALL_XCODE_TEMPLATES is also on, because those templates need the bundled
# frameworks.
set(SFML_USE_SYSTEM_DEPS ON)
# Do not install SFML's pkg-config files. Not relocatable and buggy
set(SFML_INSTALL_PKGCONFIG_FILES OFF)

FetchContent_Declare(
  SFML
  URL https://github.com/SFML/SFML/archive/refs/tags/2.6.2.tar.gz
  URL_HASH
    SHA256=15ff4d608a018f287c6a885db0a2da86ea389e516d2323629e4d4407a7ce047f
  DOWNLOAD_EXTRACT_TIMESTAMP FALSE
  PATCH_COMMAND ${_sfml_patch_command}
)
FetchContent_MakeAvailable(SFML)
