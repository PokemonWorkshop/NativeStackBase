include_guard(GLOBAL)

include(NativeDependencyInternal)
include(RedirectFindPackage)

# ##############################################################################
# Public API
# ##############################################################################

# declare_default_native_dependency()
#
# Declare a default version to use for a given native dependency. Supports five modes
#   "sysroot"           - Use the system/toolchain-installed version of the dependency through find_package.
#   "source_url"/"git"  - Fetch the source code using FetchContent
#   "bin_url"           - Download and extract the compiled dependency from a url containing a CMake config file
#   "bin_path"          - Use an already compiled dependency from a local directory containing a CMake config file
#   "cmake_adapter"     - Call a custom CMake script to expose targets to CMake
#
# It will set internal ENV variables to track the declared default native dependency. If another
# call to declare_default_native_dependency is made for the same NAME, it will check for conflicts.
#
# If the duplicate declaration conflicts with the previous one, an error will be raised.
#
# Usage:
# declare_default_native_dependency(
#   <name>
#   MODE git
#   GIT_URL <git_url>
#   GIT_TAG <git_tag>
#   [OPTIONS
#     <key>=<value>
#     <key>=<value>
#   ]
# )
# declare_default_native_dependency(
#   <name>
#   MODE source_url
#   SOURCE_URL <source_url>
#   SOURCE_HASH <source_hash>
#   [OPTIONS
#     <key>=<value>
#     <key>=<value>
#   ]
# )
# declare_default_native_dependency(
#   <name>
#   MODE bin_url
#   BIN_URL <bin_url>
#   BIN_HASH <bin_url_hash>
# )
# declare_default_native_dependency(
#   <name>
#   MODE bin_path
#   BIN_PATH <absolute_path>
# )
# declare_default_native_dependency(
#   <name>
#   MODE sysroot
# )
# declare_default_native_dependency(
#   <name>
#   MODE cmake_adapter
#   SCRIPT <full_path_to_script>
# )
#
# Named parameters:
#   MODE                - Type of source, supports "sysroot", "source_url", "git", "bin_url", "bin_path",
#                         "cmake_adapter". Defines what other parameters are required.
#
#   MODE "git" parameters:
#   GIT_URL             - The url of the git repo to fetch the source from. It must supports FetchContent.
#   GIT_TAG             - The git tag/branch/commit to checkout.
#   OPTIONS             - Optional. Build options for the dependency, given as a list of KEY=VALUE. If the
#                         value is a list, it should be quoted as "FOO=a;b".
#
#   MODE "source_url" parameters:
#   SOURCE_URL          - The url of tar/zip archive containing the source code.
#   SOURCE_HASH         - The hash for verification (e.g., "MD5=...").
#   OPTIONS             - Optional. Build options for the dependency, given as a list of KEY=VALUE. If the
#                         value is a list, it should be quoted as "FOO=a;b".
#
#   MODE "bin_url" parameters:
#   BIN_URL         - The URL of the bin_url to download. It must contains a subdirectory named "cmake"
#                          containing a valid CMake config file for find_package
#   BIN_HASH        - The hash for verification (e.g., "MD5=...").
#
#   MODE "bin_path" parameters:
#   BIN_PATH            - The absolute path to a directory holding the compiled library and a valid
#                         CMake config package for find_package. Both an install prefix and a
#                         bin_url-shaped tree (config under "cmake/") are accepted. No hash: the
#                         directory is the caller's own, there is nothing to verify it against.
#
#                         It is a path on the host, in CMake form (forward slashes, and a drive
#                         letter on Windows), and it stays a host path when cross compiling: the
#                         sysroot is not prepended to it. An MSYS2 shell path such as /c/Users/...
#                         is not one, and is rejected as a directory that does not exist.
#
#   MODE "cmake_adapter" parameters:
#   SCRIPT              - The full path (not relative) to the adapter script to call
#
# The user can override the default native dependency by calling declare_override_native_dependency, it
# must be done before the default declaration it intends to override. An override replaces the whole
# configuration, OPTIONS included.
#
function(declare_default_native_dependency dep_name)
  _parse_declare_native_dependency_args(declare_default_native_dependency)

  # Conflict check against a previous declaration
  message(CHECK_START "Checking ${dep_name} for previous default declaration")
  set(_prefix "_ND_${dep_name}")
  if(DEFINED ENV{${_prefix}_MODE})
    set(_conflicts "")
    foreach(_key IN LISTS _one_value)
      if(_key STREQUAL "NAME")
        continue()
      endif()
      if(NOT "$ENV{${_prefix}_${_key}}" STREQUAL "${ARG_${_key}}")
        string(
          APPEND
          _conflicts
          "\n  ${_key}: '$ENV{${_prefix}_${_key}}' (previous) vs '${ARG_${_key}}' (current)"
        )
      endif()
    endforeach()

    _nd_diff_options(${_prefix} _option_conflicts)
    string(APPEND _conflicts "${_option_conflicts}")

    if(_conflicts)
      message(CHECK_FAIL "uncompatible previous declaration")
      message(
        FATAL_ERROR
          "Conflicting declarations for native dependency '${dep_name}':${_conflicts}"
      )
    endif()

    message(CHECK_PASS "found compatible declaration - skipping redeclaration")
  elseif(NOT DEFINED ENV{_ND_OVERRIDE_${dep_name}_MODE})
    # First declaration - declare the ENV values
    message(CHECK_PASS "found none")
    foreach(_key IN LISTS _one_value)
      if(NOT _key STREQUAL "NAME")
        set(ENV{${_prefix}_${_key}} "${ARG_${_key}}")
      endif()
    endforeach()
    _nd_store_options(${_prefix})

    # Then actually fetch/find the dependency
    if(ARG_MODE STREQUAL "sysroot")
      _declare_nd_sysroot(${dep_name})
    elseif(ARG_MODE STREQUAL "source_url")
      _declare_nd_source_url(${dep_name} ${ARG_SOURCE_URL} ${ARG_SOURCE_HASH})
    elseif(ARG_MODE STREQUAL "git")
      _declare_nd_git(${dep_name} ${ARG_GIT_URL} ${ARG_GIT_TAG})
    elseif(ARG_MODE STREQUAL "bin_url")
      _declare_nd_bin_url(${dep_name} ${ARG_BIN_URL} ${ARG_BIN_HASH})
    elseif(ARG_MODE STREQUAL "bin_path")
      _declare_nd_bin_path(${dep_name} "${ARG_BIN_PATH}")
    elseif(ARG_MODE STREQUAL "cmake_adapter")
      _declare_nd_adapter(${dep_name} ${ARG_SCRIPT})
    else()
      message(
        FATAL_ERROR
          "declare_default_native_dependency(${dep_name}): invalid MODE '${ARG_MODE}' "
          "(expected sysroot, source_url, git, bin_url, bin_path or cmake_adapter)"
      )
    endif()
  else()
    message(
      STATUS "Found override declaration for ${dep_name} - skipping default"
    )
  endif()
endfunction()

function(declare_override_native_dependency dep_name)
  _parse_declare_native_dependency_args(declare_override_native_dependency)

  # An override only has an effect if it is declared before the default it
  # overrides: once the default has been processed the dependency is already
  # fetched, and this call would silently do nothing. _ND_<dep>_MODE is recorded
  # by declare_default_native_dependency() only when it actually processed the
  # dependency, so its presence means exactly "too late".
  if(DEFINED ENV{_ND_${dep_name}_MODE})
    message(
      FATAL_ERROR
        "declare_override_native_dependency(${dep_name}): too late, '${dep_name}' "
        "has already been declared and fetched by "
        "declare_default_native_dependency() in MODE "
        "'$ENV{_ND_${dep_name}_MODE}'. Declare the override before the default, "
        "that is above the include() that declares it."
    )
  endif()

  # Conflict check against a previous declaration
  message(CHECK_START "Checking ${dep_name} for previous override declaration")
  set(_prefix "_ND_OVERRIDE_${dep_name}")
  if(DEFINED ENV{${_prefix}_MODE})
    set(_conflicts "")
    foreach(_key IN LISTS _one_value)
      if(_key STREQUAL "NAME")
        continue()
      endif()
      if(NOT "$ENV{${_prefix}_${_key}}" STREQUAL "${ARG_${_key}}")
        string(
          APPEND
          _conflicts
          "\n  ${_key}: '$ENV{${_prefix}_${_key}}' (previous) vs '${ARG_${_key}}' (current)"
        )
      endif()
    endforeach()

    _nd_diff_options(${_prefix} _option_conflicts)
    string(APPEND _conflicts "${_option_conflicts}")

    if(_conflicts)
      message(CHECK_FAIL "uncompatible previous declaration")
      message(
        FATAL_ERROR
          "Conflicting declarations for native dependency '${dep_name}':${_conflicts}"
      )
    endif()

    message(CHECK_PASS "found compatible declaration - skipping redeclaration")
    return()
  else()
    # First declaration - declare the ENV values
    message(CHECK_PASS "found none")
    foreach(_key IN LISTS _one_value)
      if(NOT _key STREQUAL "NAME")
        set(ENV{${_prefix}_${_key}} "${ARG_${_key}}")
      endif()
    endforeach()
    _nd_store_options(${_prefix})
  endif()

  # Then actually calls the underlying logic
  if(ARG_MODE STREQUAL "sysroot")
    _declare_nd_sysroot(${dep_name})
  elseif(ARG_MODE STREQUAL "source_url")
    _declare_nd_source_url(${dep_name} ${ARG_SOURCE_URL} ${ARG_SOURCE_HASH})
  elseif(ARG_MODE STREQUAL "git")
    _declare_nd_git(${dep_name} ${ARG_GIT_URL} ${ARG_GIT_TAG})
  elseif(ARG_MODE STREQUAL "bin_url")
    _declare_nd_bin_url(${dep_name} ${ARG_BIN_URL} ${ARG_BIN_HASH})
  elseif(ARG_MODE STREQUAL "bin_path")
    _declare_nd_bin_path(${dep_name} "${ARG_BIN_PATH}")
  elseif(ARG_MODE STREQUAL "cmake_adapter")
    _declare_nd_adapter(${dep_name} ${ARG_SCRIPT})
  else()
    message(
      FATAL_ERROR
        "declare_override_native_dependency(${dep_name}): invalid MODE '${ARG_MODE}' "
        "(expected sysroot, source_url, git, bin_url, bin_path or cmake_adapter)"
    )
  endif()
endfunction()

# nd_get_dependency_mode()
#
# Report, in <out_var>, the mode a native dependency is actually provided with.
#
# This helper should mostly be used by CMake adapters looking to understand how a specific
# dependency is actually provided. (ex: SFML and its shenanigans).
#
# If you use it in any other case, think twice, you might be relying on internal details you should not depend on.
#
# Usage:
# nd_get_dependency_mode(<name> <out_var>)
#
# e.g.
#   nd_get_dependency_mode(foo _foo_mode)
#   if(_foo_mode STREQUAL "sysroot")
#     # the dependency comes installed, with whatever its config package defines
#   endif()
#
function(nd_get_dependency_mode dep_name out_var)
  if(NOT ARGC EQUAL 2)
    message(
      FATAL_ERROR
        "nd_get_dependency_mode: expected exactly <name> and <out_var>, got ${ARGC} arguments"
    )
  endif()

  _nd_get_dependency_mode(${dep_name} _nd_mode)
  set(${out_var}
      "${_nd_mode}"
      PARENT_SCOPE
  )
endfunction()

# ##############################################################################
# Misc
# ##############################################################################

# declare_override_native_dependency(
#   tracy_ruby
#   MODE source
#   SOURCE_URL git@github.com:maxmarsc/tracy-ruby.git
#   SOURCE_TAG de2e1034711e668834b8850cf85afb5693727653
# )

# Test fields, to be deleted
# declare_default_native_dependency(OpenAL MODE sysroot)
# declare_default_native_dependency(
#   tracy_ruby
#   MODE
#   source
#   SOURCE_URL
#   git@github.com:maxmarsc/tracy-ruby.git
#   SOURCE_TAG
#   "main"
# )
# declare_default_native_dependency(
#   NAME
#   Test3
#   MODE
#   bin_url
#   BIN_URL
#   "http://example.com/test.tar.gz"
#   BIN_HASH
#   "abcd1234"
# )
