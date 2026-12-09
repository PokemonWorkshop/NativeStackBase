# A dependency declaration owned by the project, as nd_import_dependency() finds it.
#
# It sets a variable as well as printing, because the two are tested separately:
# a declaration file is allowed to set variables for the tree it is adding to -
# BUILD_SHARED_LIBS, in the real repositories - and only an import that runs in
# the caller's scope lets them through.
message(STATUS "IMPORT: PROJECT FILE INCLUDED")
set(ND_IMPORT_DEMO_VAR reached)
