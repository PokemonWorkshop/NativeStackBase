include_guard(GLOBAL)

# Loading native dependency overrides from a JSON file.
#
# This exists so that a developer can change how a dependency is provided without editing any
# CMake code:
#
#   cmake -S . -B build -DND_OVERRIDE_FILE=/my/override.json
#
# The file is a user file for local experiments. It is not meant to be committed.

include(NativeDependencyInternal)

# nd_load_override_file()
#
# Read ND_OVERRIDE_FILE and record every entry as a native dependency override. Does nothing
# when the variable is empty.
#
# Call it once, from the NativeStackBase CMakeLists.txt, before any external/base/** file is
# included. Nothing is fetched here: an override is only recorded, and
# declare_default_native_dependency() fetches it when it reaches that dependency. That is
# deliberate, see below.
#
# Usage:
# nd_load_override_file()
#
# The file maps a dependency name to the same keywords declare_override_native_dependency()
# takes, so there is no second vocabulary to learn:
#
#   {
#     "freetype": {
#       "MODE": "source_url",
#       "SOURCE_URL": "http://example.com/freetype.tar.gz",
#       "SOURCE_HASH": "SHA256=...",
#       "OPTIONS": { "FT_DISABLE_PNG": true }
#     }
#   }
#
# An OPTIONS value may be a string, a boolean, a number or an array. A relative SCRIPT or BIN_PATH
# is resolved against the directory holding the JSON file.
#
# Entries are recorded by calling declare_override_native_dependency(), so every rule that
# applies to a hand-written override applies here too: the allowed modes, which keywords each
# mode requires or forbids, and the conflict check against an override declared elsewhere.
#
function(nd_load_override_file)
  if(NOT ND_OVERRIDE_FILE)
    return()
  endif()

  if(NOT EXISTS "${ND_OVERRIDE_FILE}")
    message(
      FATAL_ERROR "ND_OVERRIDE_FILE does not exist: '${ND_OVERRIDE_FILE}'"
    )
  endif()
  if(IS_DIRECTORY "${ND_OVERRIDE_FILE}")
    message(
      FATAL_ERROR
        "ND_OVERRIDE_FILE is a directory, expected a file: '${ND_OVERRIDE_FILE}'"
    )
  endif()

  # Editing the file must re-run cmake. The cache entry alone only notices a change of path,
  # not a change of contents.
  set_property(
    DIRECTORY "${CMAKE_SOURCE_DIR}"
    APPEND
    PROPERTY CMAKE_CONFIGURE_DEPENDS "${ND_OVERRIDE_FILE}"
  )

  file(READ "${ND_OVERRIDE_FILE}" _nd_json)

  string(JSON _nd_type ERROR_VARIABLE _nd_error TYPE "${_nd_json}")
  if(_nd_error)
    message(
      FATAL_ERROR "ND_OVERRIDE_FILE is not valid JSON: '${ND_OVERRIDE_FILE}'\n"
                  "  ${_nd_error}"
    )
  endif()
  if(NOT _nd_type STREQUAL "OBJECT")
    message(
      FATAL_ERROR
        "ND_OVERRIDE_FILE must hold a JSON object mapping dependency names to their "
        "override, got ${_nd_type}: '${ND_OVERRIDE_FILE}'"
    )
  endif()

  get_filename_component(_nd_json_dir "${ND_OVERRIDE_FILE}" DIRECTORY)

  string(JSON _nd_count LENGTH "${_nd_json}")
  if(_nd_count GREATER 0)
    math(EXPR _nd_last "${_nd_count} - 1")
    foreach(_nd_index RANGE 0 ${_nd_last})
      string(JSON _nd_dep MEMBER "${_nd_json}" ${_nd_index})
      _nd_override_read_entry(
        "${_nd_json}" "${_nd_dep}" "${_nd_json_dir}" _nd_args
      )
      message(STATUS "Override file: declaring '${_nd_dep}'")
      declare_override_native_dependency(${_nd_dep} ${_nd_args})
    endforeach()
  endif()

endfunction()

# ##############################################################################
# Internal functions
# ##############################################################################

# Turn one entry of the override file into the argument list
# declare_override_native_dependency() expects, for example:
#   MODE;source_url;SOURCE_URL;http://...;OPTIONS;FT_DISABLE_PNG=ON
#
# Only the shape is checked here. The meaning is checked by
# declare_override_native_dependency(), which rejects an unknown keyword or a mode that does
# not accept a given field.
function(_nd_override_read_entry json dep_name json_dir out_args)
  string(JSON _entry_type TYPE "${json}" ${dep_name})
  if(NOT _entry_type STREQUAL "OBJECT")
    message(
      FATAL_ERROR
        "Override file entry '${dep_name}' must be an object, got ${_entry_type}: "
        "'${ND_OVERRIDE_FILE}'"
    )
  endif()

  string(JSON _entry GET "${json}" ${dep_name})
  string(JSON _field_count LENGTH "${_entry}")
  if(_field_count EQUAL 0)
    message(
      FATAL_ERROR
        "Override file entry '${dep_name}' is empty: '${ND_OVERRIDE_FILE}'"
    )
  endif()

  # Built with string(APPEND), not list(APPEND), and returned as one ';'-joined string. An
  # OPTIONS value may itself be a list, and the ';' separating its items has to survive until
  # the single expansion at the call site. list(APPEND) removes that escaping, which turns
  # K=a\;b into the two arguments 'K=a' and 'b'.
  set(_args "")
  math(EXPR _last "${_field_count} - 1")
  foreach(_index RANGE 0 ${_last})
    string(JSON _key MEMBER "${_entry}" ${_index})
    string(JSON _type TYPE "${_entry}" ${_key})

    if(_key STREQUAL "OPTIONS")
      if(NOT _type STREQUAL "OBJECT")
        message(
          FATAL_ERROR
            "Override file entry '${dep_name}': OPTIONS must be an object, got ${_type}: "
            "'${ND_OVERRIDE_FILE}'"
        )
      endif()
      string(JSON _options GET "${_entry}" OPTIONS)
      _nd_override_read_options("${dep_name}" "${_options}" _option_args)
      _nd_override_append_arg(_args "OPTIONS")
      # Appended raw, because the entries are already escaped and must stay that way.
      string(APPEND _args ";${_option_args}")
      continue()
    endif()

    # Every other field is one value. A GET on a member of the wrong type returns the raw
    # JSON text and reports no error at all, so the type has to be checked rather than
    # trusted: "MODE": ["source_url"] would otherwise become the string [ "source_url" ].
    if(NOT _type MATCHES "^(STRING|BOOLEAN|NUMBER)$")
      message(
        FATAL_ERROR
          "Override file entry '${dep_name}': ${_key} must be a single value, got ${_type}: "
          "'${ND_OVERRIDE_FILE}'"
      )
    endif()

    string(JSON _value GET "${_entry}" ${_key})
    if(_key MATCHES "^(SCRIPT|BIN_PATH)$")
      _nd_override_resolve_path("${json_dir}" "${_value}" _value)
    endif()
    _nd_override_append_arg(_args "${_key}")
    _nd_override_append_arg(_args "${_value}")
  endforeach()

  set(${out_args}
      "${_args}"
      PARENT_SCOPE
  )
endfunction()

# Append one argument to a ';'-joined argument string, escaping any ';' the argument itself
# contains so that it stays a single argument when the string is expanded.
macro(_nd_override_append_arg args_var value)
  set(_nd_append_value "${value}")
  string(REPLACE ";" "\\;" _nd_append_value "${_nd_append_value}")
  if(${args_var})
    string(APPEND ${args_var} ";${_nd_append_value}")
  else()
    set(${args_var} "${_nd_append_value}")
  endif()
endmacro()

# Turn the OPTIONS object into the KEY=VALUE entries the OPTIONS keyword expects, as one
# ';'-joined string. A boolean arrives already normalised to ON or OFF by CMake's JSON
# reader. An array becomes a CMake list, whose own ';' separators are escaped.
function(_nd_override_read_options dep_name options out_args)
  string(JSON _count LENGTH "${options}")
  if(_count EQUAL 0)
    message(
      FATAL_ERROR
        "Override file entry '${dep_name}': OPTIONS is empty. Remove it instead: an absent "
        "OPTIONS means 'whatever the dependency defaults to', which is not the same as "
        "declaring none."
    )
  endif()

  set(_args "")
  math(EXPR _last "${_count} - 1")
  foreach(_index RANGE 0 ${_last})
    string(JSON _key MEMBER "${options}" ${_index})
    string(JSON _type TYPE "${options}" ${_key})

    if(_type STREQUAL "ARRAY")
      string(JSON _item_count LENGTH "${options}" ${_key})
      set(_items "")
      if(_item_count GREATER 0)
        math(EXPR _item_last "${_item_count} - 1")
        foreach(_item_index RANGE 0 ${_item_last})
          string(JSON _item GET "${options}" ${_key} ${_item_index})
          list(APPEND _items "${_item}")
        endforeach()
      endif()
      _nd_override_append_arg(_args "${_key}=${_items}")
    elseif(_type MATCHES "^(STRING|BOOLEAN|NUMBER)$")
      string(JSON _value GET "${options}" ${_key})
      _nd_override_append_arg(_args "${_key}=${_value}")
    else()
      message(
        FATAL_ERROR
          "Override file entry '${dep_name}': OPTIONS ${_key} must be a value or an array, "
          "got ${_type}: '${ND_OVERRIDE_FILE}'"
      )
    endif()
  endforeach()

  set(${out_args}
      "${_args}"
      PARENT_SCOPE
  )
endfunction()

# Resolve a path read from the override file. An absolute path is kept as it is; a relative
# one is taken from the directory holding the JSON file, which is what someone hand-writing
# that file expects.
function(_nd_override_resolve_path json_dir value out_value)
  if(IS_ABSOLUTE "${value}")
    set(_resolved "${value}")
  else()
    cmake_path(SET _resolved NORMALIZE "${json_dir}/${value}")
  endif()

  set(${out_value}
      "${_resolved}"
      PARENT_SCOPE
  )
endfunction()
