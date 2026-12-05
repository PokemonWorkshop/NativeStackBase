# An override in the file for a dependency that this build never declares does nothing,
# because an override is only recorded. A typo in the name would otherwise be invisible.
#
# A warning and not an error: a file shared between projects may legitimately name a
# dependency one of them does not use, so the configure must still succeed.
set(ND_OVERRIDE_FILE "${CMAKE_CURRENT_BINARY_DIR}/override.json")
file(WRITE "${ND_OVERRIDE_FILE}"
     "{ \"NdNeverDeclared\": { \"MODE\": \"sysroot\" } }\n"
)
nd_load_override_file()

message(STATUS "UNCONSUMED: CONFIGURE REACHED THE END")
