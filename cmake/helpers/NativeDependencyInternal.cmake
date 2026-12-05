include_guard(GLOBAL)

# Internals of the native dependency helpers: the per-mode implementations, the argument
# parsing, and the mode lookup the public API re-exports.

include(FetchContent)

# Report, in <out_var>, the mode a native dependency is actually provided with.
#
# nd_get_dependency_mode() in DeclareNativeDependency.cmake is the public spelling, and
# validates its arguments. This is the lookup itself, so that RedirectFindPackage.cmake can
# use it without depending on the public file.
function(_nd_get_dependency_mode dep_name out_var)
  if(DEFINED ENV{_ND_OVERRIDE_${dep_name}_MODE})
    set(${out_var}
        "$ENV{_ND_OVERRIDE_${dep_name}_MODE}"
        PARENT_SCOPE
    )
  elseif(DEFINED ENV{_ND_${dep_name}_MODE})
    set(${out_var}
        "$ENV{_ND_${dep_name}_MODE}"
        PARENT_SCOPE
    )
  else()
    set(${out_var}
        "NOTFOUND"
        PARENT_SCOPE
    )
  endif()
endfunction()

# ##############################################################################
# Internal functions
# ##############################################################################

# Find a library on the sysroot / system
#
# No nd_redirect_find_package() here, on purpose. This mode's contract is to use whatever the
# system provides, which includes the find modules under cmake/modules/. A redirect would
# shadow them - it outranks module mode - and silently drop the legacy variables they are
# required to set.
function(_declare_nd_sysroot dep_name)
  find_package(${dep_name} REQUIRED GLOBAL)
endfunction()

# Download the source code of a library from an url
function(_declare_nd_source_url dep_name url hash)
  _nd_apply_options(${dep_name})
  FetchContent_Declare(
    ${dep_name}
    URL ${url}
    URL_HASH ${hash}
    DOWNLOAD_EXTRACT_TIMESTAMP FALSE OVERRIDE_FIND_PACKAGE
  )
  FetchContent_MakeAvailable(${dep_name})
endfunction()

# Download the source code of a library from a git repository
function(_declare_nd_git dep_name url tag)
  _nd_apply_options(${dep_name})
  FetchContent_Declare(
    ${dep_name}
    GIT_REPOSITORY ${url}
    GIT_TAG ${tag}
    OVERRIDE_FIND_PACKAGE
    # TODO: enable GIT_SHALLOW for branches / tags by adding a specific flag
  )
  FetchContent_MakeAvailable(${dep_name})
endfunction()

# Download the compiled code of a library from a bin_url
function(_declare_nd_bin_url dep_name url hash)
  # Download the tar ball, checks its hash and extract it
  FetchContent_Declare(
    ${dep_name}_bin
    URL ${url}
    URL_HASH ${hash}
    DOWNLOAD_EXTRACT_TIMESTAMP FALSE
  )
  FetchContent_MakeAvailable(${dep_name}_bin)
  # FetchContent reports its directories under the lowercased name, whatever
  # case the dependency was declared with.
  string(TOLOWER "${dep_name}" _lc_dep_name)
  FetchContent_GetProperties(${_lc_dep_name}_bin)

  _nd_find_prebuilt(${dep_name} "${${_lc_dep_name}_bin_SOURCE_DIR}")
endfunction()

# Use an already compiled library from a local directory
function(_declare_nd_bin_path dep_name path)
  # find_package would otherwise report a wrong path as the generic "could not
  # find a package configuration file", which never mentions the path at all.
  if(NOT IS_ABSOLUTE "${path}")
    message(FATAL_ERROR "BIN_PATH must be an absolute path, got '${path}'")
  endif()
  if(NOT IS_DIRECTORY "${path}")
    message(
      FATAL_ERROR "BIN_PATH does not name an existing directory: '${path}'"
    )
  endif()

  _nd_find_prebuilt(${dep_name} "${path}")
endfunction()

# Find the config package of a dependency that is already compiled, under <prefix>.
#
# NO_DEFAULT_PATH: keep the system packages out
# NO_CMAKE_FIND_ROOT_PATH: keep the sysroot out
# GLOBAL: make the found package available globally
#
# <prefix> is the root of the prebuilt tree (containing /lib, /include, etc.) not the
# directory holding the config file (not /lib/cmake)
function(_nd_find_prebuilt dep_name prefix)
  find_package(
    ${dep_name}
    REQUIRED
    PATHS
    "${prefix}"
    NO_DEFAULT_PATH
    NO_CMAKE_FIND_ROOT_PATH
    GLOBAL
  )

  # After the find, never before: a redirect in place first would satisfy the call above and
  # the real config would never be read.
  nd_redirect_find_package(${dep_name})
endfunction()

function(_declare_nd_adapter dep_name script_path)
  if(IS_ABSOLUTE ${script_path}
     AND EXISTS ${script_path}
     AND (NOT IS_DIRECTORY ${script_path})
  )
    include(${script_path})
  else()
    message(
      FATAL_ERROR
        "${script_path} is not a valid, absolute, cmake-adapter script path"
    )
  endif()
endfunction()

# Fetch or find <dep_name>, using the ARG_* values and the parsed OPTIONS left in the calling
# scope by _parse_declare_native_dependency_args() or _nd_read_override_record().
#
# Both declare_default_native_dependency() and the override path dispatch through here, so
# the mode list exists in one place.
function(_nd_provision_dependency dep_name)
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
    # Unreachable through the public API: _parse_declare_native_dependency_args() rejects an
    # unknown mode first. Kept so that a new mode added there and forgotten here is loud.
    message(
      FATAL_ERROR
        "_nd_provision_dependency(${dep_name}): invalid MODE '${ARG_MODE}' "
        "(expected sysroot, source_url, git, bin_url, bin_path or cmake_adapter)"
    )
  endif()
endfunction()

# ##############################################################################
# Internal macros
# ##############################################################################

# Helper macro to parse functions arguments for both:
# - declare_default_native_dependency
# - declare_override_native_dependency
macro(_parse_declare_native_dependency_args function_name)
  set(_options "")
  set(_one_value
      MODE
      SOURCE_URL
      SOURCE_HASH
      GIT_URL
      GIT_TAG
      BIN_URL
      BIN_HASH
      BIN_PATH
      SCRIPT
  )
  set(_multi_value OPTIONS)
  cmake_parse_arguments(
    PARSE_ARGV 1 ARG "${_options}" "${_one_value}" "${_multi_value}"
  )

  if(ARG_UNPARSED_ARGUMENTS)
    message(
      FATAL_ERROR
        "${function_name}: unknown arguments: ${ARG_UNPARSED_ARGUMENTS}"
    )
  endif()
  if(ARG_KEYWORDS_MISSING_VALUES)
    message(
      FATAL_ERROR
        "${function_name}: missing value for: ${ARG_KEYWORDS_MISSING_VALUES}"
    )
  endif()

  foreach(_arg MODE)
    if(NOT ARG_${_arg})
      message(FATAL_ERROR "${function_name}: ${_arg} is required")
    endif()
  endforeach()

  # Per-mode required / forbidden keywords. OPTIONS is forbidden for the modes
  # that consume a prebuilt artefact, where it could only be silently ignored.
  if(ARG_MODE STREQUAL "sysroot")
    set(_required "")
    set(_forbidden
        SOURCE_URL
        SOURCE_HASH
        GIT_URL
        GIT_TAG
        BIN_URL
        BIN_HASH
        BIN_PATH
        SCRIPT
        OPTIONS
    )
  elseif(ARG_MODE STREQUAL "source_url")
    set(_required SOURCE_URL SOURCE_HASH)
    set(_forbidden BIN_URL BIN_HASH BIN_PATH SCRIPT GIT_URL GIT_TAG)
  elseif(ARG_MODE STREQUAL "bin_url")
    set(_required BIN_URL BIN_HASH)
    set(_forbidden
        SOURCE_URL
        SOURCE_HASH
        BIN_PATH
        SCRIPT
        GIT_URL
        GIT_TAG
        OPTIONS
    )
  elseif(ARG_MODE STREQUAL "bin_path")
    set(_required BIN_PATH)
    set(_forbidden
        SOURCE_URL
        SOURCE_HASH
        BIN_URL
        BIN_HASH
        SCRIPT
        GIT_URL
        GIT_TAG
        OPTIONS
    )
  elseif(ARG_MODE STREQUAL "git")
    set(_required GIT_URL GIT_TAG)
    set(_forbidden SOURCE_URL SOURCE_HASH BIN_URL BIN_HASH BIN_PATH SCRIPT)
  elseif(ARG_MODE STREQUAL "cmake_adapter")
    set(_required SCRIPT)
    set(_forbidden SOURCE_URL SOURCE_HASH BIN_URL BIN_HASH BIN_PATH OPTIONS)
  else()
    message(
      FATAL_ERROR
        "${function_name}(${dep_name}): invalid MODE '${ARG_MODE}' "
        "(expected sysroot, source_url, git, bin_url, bin_path, cmake_adapter)"
    )
  endif()

  foreach(_arg IN LISTS _required)
    if(NOT ARG_${_arg})
      message(
        FATAL_ERROR
          "${function_name}(${dep_name}): ${_arg} is required in MODE ${ARG_MODE}"
      )
    endif()
  endforeach()
  foreach(_arg IN LISTS _forbidden)
    if(DEFINED ARG_${_arg})
      message(
        FATAL_ERROR
          "${function_name}(${dep_name}): ${_arg} is not allowed in MODE ${ARG_MODE}"
      )
    endif()
  endforeach()

  _nd_parse_options(${function_name} ${dep_name})
endmacro()

# Validate and normalise the OPTIONS keyword into:
#   _ARG_OPTION_KEYS      - the option names, sorted
#   _ARG_OPTION_VAL_<key> - the value declared for each option name
#
# OPTIONS is optional: with the keyword absent, ARG_OPTIONS is undefined, the
# loop below runs zero times and the key list stays empty. A bare OPTIONS with
# no entries is already rejected by the ARG_KEYWORDS_MISSING_VALUES check.
#
# This is a macro so that the results land in the caller's scope, where the
# conflict check, the recording and the apply step all read them from.
macro(_nd_parse_options function_name dep_name)
  # Reset: a macro has no scope of its own, so a key list left over from an
  # earlier declaration in the same directory scope must not leak into this one.
  set(_ARG_OPTION_KEYS "")
  foreach(_option_item IN LISTS ARG_OPTIONS)
    if(NOT _option_item MATCHES "^([A-Za-z_][A-Za-z0-9_]*)=(.*)$")
      message(
        FATAL_ERROR
          "${function_name}(${dep_name}): malformed OPTIONS entry '${_option_item}', "
          "expected KEY=VALUE (quote the entry if its value contains ';')"
      )
    endif()
    set(_option_key "${CMAKE_MATCH_1}")
    if(_option_key IN_LIST _ARG_OPTION_KEYS)
      message(
        FATAL_ERROR
          "${function_name}(${dep_name}): OPTIONS declares '${_option_key}' more than once"
      )
    endif()
    list(APPEND _ARG_OPTION_KEYS "${_option_key}")
    set(_ARG_OPTION_VAL_${_option_key} "${CMAKE_MATCH_2}")
  endforeach()
  # Sorted, so that the order OPTIONS are written in is not significant
  list(SORT _ARG_OPTION_KEYS)
endmacro()

# Apply the declared OPTIONS as normal variables, for a dependency that is about
# to be brought into the source tree.
#
# This is a macro: the variables have to land in the scope that goes on to call
# FetchContent_MakeAvailable()/add_subdirectory(), which is the caller's.
macro(_nd_apply_options dep_name)
  # A dependency whose cmake_minimum_required() asks for less than 3.13, without
  # the ...<max> range form, keeps CMP0077 at OLD. Its option() calls would then
  # ignore the normal variables set below and silently fall back to the upstream
  # defaults. Scoped to this subtree, like the options themselves.
  set(CMAKE_POLICY_DEFAULT_CMP0077 NEW)

  foreach(_option_key IN LISTS _ARG_OPTION_KEYS)
    # Catch an option that something else already set: the declaration is meant
    # to be the single source of truth, and it is about to win silently.
    if(DEFINED ${_option_key} AND NOT "${${_option_key}}" STREQUAL
                                  "${_ARG_OPTION_VAL_${_option_key}}"
    )
      message(
        AUTHOR_WARNING
          "Native dependency '${dep_name}': '${_option_key}' was already set to "
          "'${${_option_key}}' outside of OPTIONS (a consumer's CMakeLists, or -D on "
          "the command line). The declared value "
          "'${_ARG_OPTION_VAL_${_option_key}}' takes precedence."
      )
    endif()
    set(${_option_key} "${_ARG_OPTION_VAL_${_option_key}}")
  endforeach()
endmacro()

# Record the declared OPTIONS for a later conflict check, in the same internal
# ENV namespace <prefix> that the declaration's own fields are recorded in:
# "_ND_<dep>" for a default, "_ND_OVERRIDE_<dep>" for an override.
#
# The key list and each value are kept apart, rather than as one "K=V;K=V" blob,
# so that a value which is itself a list survives the round-trip and so that the
# diff below can tell "declared by only one of the two" from "declared by both
# with different values".
function(_nd_store_options prefix)
  foreach(_key IN LISTS _ARG_OPTION_KEYS)
    set(ENV{${prefix}_OPTION_${_key}} "${_ARG_OPTION_VAL_${_key}}")
  endforeach()
  set(ENV{${prefix}_OPTIONS} "${_ARG_OPTION_KEYS}")
endfunction()

# Compare the OPTIONS of the current declaration against the recorded ones and
# return the differences, one line per option, in <out_conflicts>.
#
# An option declared by one of the two but not the other is a difference: not
# declaring an option means "whatever upstream defaults to", which is not the
# same as asking for a value. Values are compared as exact strings - ON and TRUE
# are reported as a conflict, because the variable's type is unknown here and a
# STRING option may legitimately hold the literal "ON". A false negative would
# put back exactly the silent divergence this check exists to catch.
function(_nd_diff_options prefix out_conflicts)
  set(_prev_keys "$ENV{${prefix}_OPTIONS}")

  set(_all ${_prev_keys} ${_ARG_OPTION_KEYS})
  if(_all)
    list(REMOVE_DUPLICATES _all)
    list(SORT _all)
  endif()

  set(_conflicts "")
  foreach(_key IN LISTS _all)
    set(_was "<not declared>")
    set(_now "<not declared>")
    if(_key IN_LIST _prev_keys)
      set(_was "'$ENV{${prefix}_OPTION_${_key}}'")
    endif()
    if(_key IN_LIST _ARG_OPTION_KEYS)
      set(_now "'${_ARG_OPTION_VAL_${_key}}'")
    endif()
    if(NOT _was STREQUAL _now)
      string(APPEND _conflicts
             "\n  OPTIONS ${_key}: ${_was} (previous) vs ${_now} (current)"
      )
    endif()
  endforeach()

  set(${out_conflicts}
      "${_conflicts}"
      PARENT_SCOPE
  )
endfunction()

# Read the override recorded for <dep_name> back into the ARG_* and option variables that
# _nd_provision_dependency() reads, so that it can fetch what the override asked for.
#
# A macro for the same reason as above: the values have to land in the calling scope.
macro(_nd_read_override_record dep_name)
  set(_nd_override_prefix "_ND_OVERRIDE_${dep_name}")

  # The same field list _parse_declare_native_dependency_args() records, so a field added
  # there is carried here without a second list to update.
  set(_one_value
      MODE
      SOURCE_URL
      SOURCE_HASH
      GIT_URL
      GIT_TAG
      BIN_URL
      BIN_HASH
      BIN_PATH
      SCRIPT
  )
  foreach(_key IN LISTS _one_value)
    set(ARG_${_key} "$ENV{${_nd_override_prefix}_${_key}}")
  endforeach()

  # _nd_apply_options() reads these two, and a value that is itself a list survives because
  # each one was stored under its own key.
  set(_ARG_OPTION_KEYS "$ENV{${_nd_override_prefix}_OPTIONS}")
  foreach(_key IN LISTS _ARG_OPTION_KEYS)
    set(_ARG_OPTION_VAL_${_key} "$ENV{${_nd_override_prefix}_OPTION_${_key}}")
  endforeach()
endmacro()

# Warn about every override that no dependency declaration ever used. A typo in a dependency
# name would otherwise do nothing and report nothing.
#
# A warning and not an error: listing a dependency that this particular build does not use is
# a reasonable thing to do with a file shared between several projects.
function(_nd_override_warn_unconsumed)
  # Copied to a normal variable first: foreach(IN LISTS) takes variable names, and would
  # look for one literally called "ENV{_ND_OVERRIDE_DEPS}" rather than reading the
  # environment.
  set(_recorded "$ENV{_ND_OVERRIDE_DEPS}")
  foreach(_dep IN LISTS _recorded)
    if(NOT DEFINED ENV{_ND_OVERRIDE_${_dep}_CONSUMED})
      message(
        AUTHOR_WARNING
          "Override for '${_dep}' was never used: no declare_default_native_dependency"
          "(${_dep}) ran in this build. Check the spelling, or remove the entry."
      )
    endif()
  endforeach()
endfunction()

# Schedule the check above, once per configure.
#
# Deferred to the end of the top-level directory rather than run on the spot: at the moment an
# override is recorded, no dependency has been declared yet, so every override would look
# unused. Called from declare_override_native_dependency(), which both override sources go
# through, so the file loader needs no scheduling of its own.
function(_nd_schedule_unconsumed_override_check)
  get_property(_scheduled GLOBAL PROPERTY _ND_UNCONSUMED_CHECK_SCHEDULED)
  if(_scheduled)
    return()
  endif()
  set_property(GLOBAL PROPERTY _ND_UNCONSUMED_CHECK_SCHEDULED TRUE)
  cmake_language(
    DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL _nd_override_warn_unconsumed
  )
endfunction()
