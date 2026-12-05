# An override for a dependency that is never declared does nothing, because an override is
# only recorded. A typo in the name would otherwise be invisible. Both override sources are
# reported the same way, so this one uses the CMake function rather than the file.
#
# A warning and not an error: the configure must still succeed.
declare_override_native_dependency(NdNeverDeclared MODE sysroot)

message(STATUS "UNCONSUMED: CONFIGURE REACHED THE END")
