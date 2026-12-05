# OPTIONS values may be a string, a boolean, a number or an array.
#
# The boolean is checked end to end, because CMake's JSON reader normalises true to ON and
# the fixture prints DEMO_OTHER. The array and the number are checked on the recorded value
# instead: the fixture declares no option for them, and what matters is that the array
# survives as a real CMake list rather than being split into separate OPTIONS entries.
set(ND_OVERRIDE_FILE "${CMAKE_CURRENT_BINARY_DIR}/override.json")
file(
  WRITE "${ND_OVERRIDE_FILE}"
  "{
  \"demodep\": {
    \"MODE\": \"source_url\",
    \"SOURCE_URL\": \"${ND_DEP_ARCHIVE}\",
    \"SOURCE_HASH\": \"${ND_DEP_HASH}\",
    \"OPTIONS\": {
      \"DEMO_OTHER\": true,
      \"DEMO_LIST\": [\"a\", \"b\"],
      \"DEMO_NUM\": 7
    }
  }
}
"
)
nd_load_override_file()

if(NOT "$ENV{_ND_OVERRIDE_demodep_OPTION_DEMO_LIST}" STREQUAL "a;b")
  message(
    FATAL_ERROR
      "TYPES: array became '$ENV{_ND_OVERRIDE_demodep_OPTION_DEMO_LIST}'"
  )
endif()
if(NOT "$ENV{_ND_OVERRIDE_demodep_OPTION_DEMO_NUM}" STREQUAL "7")
  message(
    FATAL_ERROR
      "TYPES: number became '$ENV{_ND_OVERRIDE_demodep_OPTION_DEMO_NUM}'"
  )
endif()

declare_default_native_dependency(
  demodep
  MODE source_url
  SOURCE_URL "${ND_DEP_ARCHIVE}"
  SOURCE_HASH "${ND_DEP_HASH}"
)
