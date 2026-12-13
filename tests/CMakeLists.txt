# ##############################################################################
# Helper test suite
#
# Every case is a separate cmake configure run: the helpers record declarations
# in internal ENV variables, which live as long as the cmake process, so cases
# have to be isolated by process rather than by scope. CTest drives them and
# judges each one on what the configure printed. See README.md.
# ##############################################################################

set(ND_TEST_FIXTURES "${CMAKE_CURRENT_SOURCE_DIR}/fixtures")

# nd_pack_fixture(<dir> <out_archive_var> <out_hash_var>)
#
# Packs fixtures/<dir> into an archive and returns its path and SHA-256. Packing
# at configure time rather than committing a tarball keeps the repository
# text-only, and still gives the download modes a real archive and a real hash to
# verify instead of a stub.
function(nd_pack_fixture dir out_archive out_hash)
  set(_archive "${CMAKE_CURRENT_BINARY_DIR}/${dir}.tar.gz")
  execute_process(
    COMMAND ${CMAKE_COMMAND} -E tar czf "${_archive}" .
    WORKING_DIRECTORY "${ND_TEST_FIXTURES}/${dir}"
    RESULT_VARIABLE _tar_result
    OUTPUT_VARIABLE _tar_output
    ERROR_VARIABLE _tar_output
  )
  if(NOT _tar_result EQUAL 0)
    message(FATAL_ERROR "Failed to pack the ${dir} fixture: ${_tar_output}")
  endif()
  file(SHA256 "${_archive}" _sha256)
  set(${out_archive}
      "${_archive}"
      PARENT_SCOPE
  )
  set(${out_hash}
      "SHA256=${_sha256}"
      PARENT_SCOPE
  )
endfunction()

nd_pack_fixture(demodep ND_TEST_ARCHIVE ND_TEST_HASH)
nd_pack_fixture(binpkg ND_TEST_BIN_ARCHIVE ND_TEST_BIN_HASH)

# Repack when a fixture changes, which a plain execute_process would not catch.
file(GLOB_RECURSE _fixture_files CONFIGURE_DEPENDS "${ND_TEST_FIXTURES}/*")
set_property(
  DIRECTORY
  APPEND
  PROPERTY CMAKE_CONFIGURE_DEPENDS ${_fixture_files}
)

# nd_add_case(<name> PASS <regex>... [EXPECT_ERROR])
#
# Registers cases/<name>.cmake as a test. The case is configured as the harness
# project in a build directory of its own, so that cases can run in parallel.
#
# PASS         - the test passes when the configure output matches any of these.
#                Keep each one short: CMake wraps the text of its warnings and
#                errors, and a long regex can end up straddling a line break.
#                message(STATUS) output is never wrapped.
# EXPECT_ERROR - the case is meant to end in a FATAL_ERROR. Without it, a case
#                that matched PASS but still errored somewhere counts as failed.
function(nd_add_case name)
  cmake_parse_arguments(PARSE_ARGV 1 ARG "EXPECT_ERROR" "" "PASS")
  if(ARG_UNPARSED_ARGUMENTS)
    message(
      FATAL_ERROR "nd_add_case: unknown arguments: ${ARG_UNPARSED_ARGUMENTS}"
    )
  endif()
  if(NOT ARG_PASS)
    message(FATAL_ERROR "nd_add_case(${name}): PASS is required")
  endif()

  set(_case "${CMAKE_CURRENT_SOURCE_DIR}/cases/${name}.cmake")
  if(NOT EXISTS "${_case}")
    message(FATAL_ERROR "nd_add_case(${name}): no such case file: ${_case}")
  endif()

  add_test(
    NAME ${name}
    COMMAND
      ${CMAKE_COMMAND} --fresh -S "${CMAKE_CURRENT_SOURCE_DIR}/harness" -B
      "${CMAKE_CURRENT_BINARY_DIR}/cases/${name}"
      "-DND_HELPERS_DIR=${PROJECT_SOURCE_DIR}/cmake/helpers"
      "-DND_CASE=${_case}" "-DND_FIXTURES_DIR=${ND_TEST_FIXTURES}"
      "-DND_DEP_ARCHIVE=${ND_TEST_ARCHIVE}" "-DND_DEP_HASH=${ND_TEST_HASH}"
      "-DND_BIN_ARCHIVE=${ND_TEST_BIN_ARCHIVE}"
      "-DND_BIN_HASH=${ND_TEST_BIN_HASH}"
  )
  set_tests_properties(${name} PROPERTIES PASS_REGULAR_EXPRESSION "${ARG_PASS}")
  if(NOT ARG_EXPECT_ERROR)
    set_tests_properties(
      ${name} PROPERTIES FAIL_REGULAR_EXPRESSION "CMake Error"
    )
  endif()
endfunction()

# ##############################################################################
# Target scope
#
# find_package() creates IMPORTED targets scoped to the directory that called it,
# while the in-tree modes create ordinary, global ones. Unless the find modes ask
# for GLOBAL, a dependency declared inside one sub-repo never reaches its
# siblings, the two kinds of mode stop being interchangeable, and an alias cannot
# be put on the imported target at all. None of that fails loudly on its own, so
# it is pinned here.
# ##############################################################################

nd_add_case(source-url-targets-are-global PASS "SCOPE sibling: VISIBLE")
nd_add_case(sysroot-targets-are-global PASS "SCOPE sibling: VISIBLE")
nd_add_case(bin-url-targets-are-global PASS "SCOPE sibling: VISIBLE")
nd_add_case(bin-path-targets-are-global PASS "SCOPE sibling: VISIBLE")
nd_add_case(
  bin-url-ignores-system-package EXPECT_ERROR PASS
  "Could not find a package configuration file"
)
nd_add_case(
  bin-path-ignores-system-package EXPECT_ERROR PASS
  "Could not find a package configuration file"
)
nd_add_case(
  bin-path-ignores-find-root-path PASS "ROOT PATH: HOST PATH HONOURED"
)
nd_add_case(sysroot-targets-can-be-aliased PASS "ALIAS ACCEPTED")

# ##############################################################################
# find_package resolution
#
# External projects brought into the tree call find_package() themselves, with a
# spelling we do not control. Nothing the helper does to its own call carries
# over to theirs: <Pkg>_DIR is keyed on the exact casing declared, and module
# mode is searched before config mode anyway. Only a config file in
# CMAKE_FIND_PACKAGE_REDIRECTS_DIR outranks a find module, and only the
# lowercase-hyphen form of its name matches every capitalisation.
#
# Without it the external project resolves the dependency from the host system
# and links a different copy of the library than the rest of the tree - which
# fails nowhere and is the reason these cases exist.
# ##############################################################################

nd_add_case(
  bin-path-find-package-resolves PASS "REDIRECT: RESOLVED VIA REDIRECT"
)
nd_add_case(
  bin-url-find-package-resolves PASS "REDIRECT: RESOLVED VIA REDIRECT"
)
nd_add_case(redirect-beats-find-module PASS "REDIRECT: FIND MODULE BYPASSED")
nd_add_case(redirect-matches-any-case PASS "REDIRECT: ANY CASE RESOLVED")
nd_add_case(sysroot-is-not-redirected PASS "SYSROOT: NOT REDIRECTED")
nd_add_case(redirect-rejects-components EXPECT_ERROR PASS "cannot be satisfied")
nd_add_case(redirect-honours-version PASS "VERSION: MISMATCH REFUSED")
nd_add_case(redirect-version-fallback PASS "FALLBACK: ANY VERSION ACCEPTED")

# ##############################################################################
# Legacy find_package variables
#
# A redirected package sets no variables, only targets. A consumer written
# before CMake had usable targets reads variables named by string instead -
# SFML 2.6 does - so nd_redirect_find_package_legacy() publishes the documented
# result names into the -extra.cmake hook the redirect includes.
#
# The names it writes are the documented ones. A consumer reading a find
# module's internal names instead binds those in its own adapter, which is why
# nothing here tests <PREFIX>_LIBRARY.
# ##############################################################################

nd_add_case(legacy-vars-published PASS "LEGACY: VARIABLES PUBLISHED")
nd_add_case(legacy-vars-target-order PASS "LEGACY: ORDER PRESERVED")
nd_add_case(legacy-vars-custom-prefix PASS "LEGACY: PREFIX HONOURED")
nd_add_case(legacy-vars-extra-vars PASS "LEGACY: EXTRA VARS WRITTEN")
nd_add_case(legacy-vars-skipped-for-sysroot PASS "LEGACY: SYSROOT SKIPPED")
nd_add_case(legacy-vars-rejects-undeclared EXPECT_ERROR PASS "has not been")
nd_add_case(
  legacy-vars-rejects-missing-target EXPECT_ERROR PASS "which is not a target"
)

# ##############################################################################
# Patch series
#
# nd_patch_series_command() validates the series while configuring; the script it
# returns applies it when the dependency is populated. Both halves fail loudly,
# which is the whole point: a patch step that reports success without patching
# anything is indistinguishable from one that worked.
# ##############################################################################

nd_add_case(
  patch-series-rejects-missing-series EXPECT_ERROR PASS "no series file at"
)
nd_add_case(
  patch-series-rejects-empty-series EXPECT_ERROR PASS "lists no patches"
)
nd_add_case(
  patch-series-rejects-missing-patch EXPECT_ERROR PASS "which does not exist"
)
nd_add_case(patch-series-applies-in-order PASS "PATCH SERIES APPLIED")
nd_add_case(patch-series-reports-apply-failure PASS "FAILURE REPORTED")
nd_add_case(patch-series-rejects-fuzzy-context PASS "FUZZ REJECTED")

# ##############################################################################
# OPTIONS - behaviour
# ##############################################################################

nd_add_case(
  options-applied-to-old-policy-dep PASS
  "DEP SEES DEMO_OPT='ON' DEMO_OTHER='OFF'"
)
nd_add_case(options-absent PASS "DEP SEES DEMO_OPT='OFF' DEMO_OTHER='OFF'")
nd_add_case(options-list-valued PASS "DEP SEES DEMO_OPT='a;b'")
nd_add_case(options-not-leaked PASS "OPTIONS DID NOT LEAK")
nd_add_case(options-order-independent PASS "skipping redeclaration")
nd_add_case(options-guard-set-outside PASS "was already set to")

# ##############################################################################
# Conflict detection
# ##############################################################################

nd_add_case(redeclaration-compatible PASS "skipping redeclaration")
nd_add_case(conflict-option-values EXPECT_ERROR PASS "OPTIONS DEMO_OPT: 'ON'")
nd_add_case(
  conflict-option-declared-vs-omitted EXPECT_ERROR PASS "vs <not declared>"
)
nd_add_case(conflict-source-hash EXPECT_ERROR PASS "SOURCE_HASH: ")

# ##############################################################################
# Overrides
# ##############################################################################

nd_add_case(
  override-replaces-default PASS "DEP SEES DEMO_OPT='OFF' DEMO_OTHER='ON'"
)
nd_add_case(override-then-default-then-override PASS "skipping redeclaration")
nd_add_case(override-conflicting EXPECT_ERROR PASS "OPTIONS DEMO_OTHER: 'ON'")
nd_add_case(override-declared-too-late EXPECT_ERROR PASS "too late")

# ##############################################################################
# nd_get_dependency_mode
# ##############################################################################

nd_add_case(get-mode-default PASS "MODE REPORTED: source_url")
nd_add_case(get-mode-override-wins PASS "MODE REPORTED: sysroot")
nd_add_case(get-mode-undeclared PASS "MODE REPORTED: NOTFOUND")
nd_add_case(
  get-mode-survives-reinclude PASS "REINCLUDE: MODE REPORTED: bin_path"
)
nd_add_case(get-mode-rejects-extra-args EXPECT_ERROR PASS "expected exactly")

# ##############################################################################
# Override file
#
# A developer can redirect a dependency with a JSON file and no CMake edit:
#   cmake -S . -B build -DND_OVERRIDE_FILE=/my/override.json
#
# An override is only recorded, never fetched on the spot. That is what makes
# the order of the entries irrelevant: string(JSON MEMBER) returns them sorted,
# which has nothing to do with the order dependencies need each other in.
# ##############################################################################

nd_add_case(override-file-absent PASS "DEP SEES DEMO_OPT='ON' DEMO_OTHER='OFF'")
nd_add_case(override-file-missing EXPECT_ERROR PASS "does not exist")
nd_add_case(
  override-file-not-an-object EXPECT_ERROR PASS "must hold a JSON object"
)
nd_add_case(
  override-file-entry-not-an-object EXPECT_ERROR PASS "must be an object"
)
nd_add_case(
  override-file-rejects-unknown-key EXPECT_ERROR PASS "unknown arguments"
)
nd_add_case(
  override-file-rejects-wrong-type EXPECT_ERROR PASS "must be a single value"
)
nd_add_case(
  override-file-rejects-options-wrong-type EXPECT_ERROR PASS
  "must be a value or"
)
nd_add_case(override-file-relative-script PASS "RELPATH: ADAPTER RAN")
nd_add_case(
  override-file-order-independent PASS "ORDER: ADAPTER SAW THE TARGET"
)
nd_add_case(
  override-file-replaces-default PASS "DEP SEES DEMO_OPT='OFF' DEMO_OTHER='ON'"
)
nd_add_case(
  override-file-option-types PASS "DEP SEES DEMO_OPT='OFF' DEMO_OTHER='ON'"
)
nd_add_case(
  override-file-conflicts-with-cmake-override EXPECT_ERROR PASS
  "OPTIONS DEMO_OTHER"
)
nd_add_case(override-file-warns-unconsumed PASS "was never used")
nd_add_case(cmake-override-warns-unconsumed PASS "was never used")
nd_add_case(override-not-fetched-twice PASS "TWICE: FETCHED ONCE")

# ##############################################################################
# Relocatable install
#
# CMake gives a built library the build tree as its run-time search path, then
# strips that to nothing on install unless CMAKE_INSTALL_RPATH says otherwise -
# so an installed library cannot find the libraries beside it at all. Nothing
# fails at build time, and nothing fails at install time either; it fails when
# somebody runs the installed tree on another machine.
#
# These cases cover what the macro writes. What they cannot cover is the result:
# the harness is LANGUAGES NONE, so no binary is ever linked here. That needs a
# real build and readelf -d.
# ##############################################################################

nd_add_case(install-rpath-set PASS "RPATH: SET TO")
nd_add_case(install-rpath-states-defaults PASS "DEFAULTS: ALL THREE")
nd_add_case(install-rpath-idempotent PASS "IDEMPOTENT: FLAG APPENDED ONCE")
nd_add_case(install-rpath-apple-ids PASS "APPLE: IDS DEFERRED")
nd_add_case(install-rpath-warns-when-late PASS "non-relocatable")

# ##############################################################################
# Ruby extensions
#
# Ruby requires an extension by its file name, foo.<DLEXT>, and DLEXT is not
# the platform's shared-library suffix everywhere (MinGW Ruby loads .so DLLs). A
# wrong name or suffix fails only when the extension is required.
#
# The extensions are IMPORTED stand-ins and Ruby::ruby a proxy carrying
# RUBY_DLEXT: the harness enables no language, so a real MODULE target cannot be
# generated, and no Ruby is needed to check what the helper reads and sets.
# ##############################################################################

nd_add_case(ruby-ext-module-marked PASS "RUBY EXT: MODULE MARKED")
nd_add_case(ruby-ext-suffix-from-dlext PASS "RUBY EXT: SUFFIX FROM DLEXT")
nd_add_case(ruby-ext-apple-loader-path PASS "RUBY EXT: LOADER PATH")
nd_add_case(ruby-ext-windows-no-rpath PASS "RUBY EXT: NO RPATH ON WINDOWS")
nd_add_case(ruby-ext-static-untouched PASS "RUBY EXT: STATIC UNTOUCHED")
nd_add_case(ruby-ext-rejects-missing-target EXPECT_ERROR PASS "not found")
nd_add_case(ruby-ext-rejects-shared EXPECT_ERROR PASS "must be MODULE")
nd_add_case(
  ruby-ext-requires-ruby-target EXPECT_ERROR PASS "Ruby::ruby target not found"
)
nd_add_case(ruby-ext-requires-dlext EXPECT_ERROR PASS "Failed to get Ruby")

# ##############################################################################
# Importing declarations
#
# A dependency is declared in a file of its own and provisioned by including it.
# The alternative - putting each repository's root on CMAKE_MODULE_PATH so that
# include(external/base/foo) resolves - fails quietly in two ways: two
# repositories holding the same relative path are picked between on list order,
# and every root also becomes a find_package() module search directory for the
# whole tree, fetched subprojects included.
#
# So the import is a pair of macros that resolve the path themselves. Macros,
# because including a declaration is what provisions the dependency, and a
# declaration sets variables for the tree it is adding to.
# ##############################################################################

nd_add_case(
  import-dependency-includes-file PASS "IMPORT: PROJECT FILE INCLUDED"
)
nd_add_case(
  import-dependency-anchors-on-project-root PASS
  "IMPORT: PROJECT FILE INCLUDED"
)
nd_add_case(
  import-dependency-runs-in-caller-scope PASS "IMPORT: VARIABLE REACHED CALLER"
)
nd_add_case(
  import-dependency-rejects-missing EXPECT_ERROR PASS "no such dependency in"
)
nd_add_case(
  import-dependency-rejects-extra-args EXPECT_ERROR PASS
  "expected exactly one dependency name"
)
nd_add_case(
  import-base-dependency-includes-file PASS "IMPORT: BASE FILE INCLUDED"
)
nd_add_case(
  import-base-dependency-finds-its-adapter PASS
  "IMPORT: ADAPTER BESIDE DECLARATION"
)
nd_add_case(
  import-base-dependency-rejects-missing EXPECT_ERROR PASS
  "no such base dependency"
)
nd_add_case(
  import-base-dependency-requires-base-dir EXPECT_ERROR PASS "is not set"
)

# ##############################################################################
# Argument validation
# ##############################################################################

nd_add_case(options-malformed-entry EXPECT_ERROR PASS "malformed OPTIONS entry")
nd_add_case(options-duplicate-key EXPECT_ERROR PASS "more than once")
nd_add_case(options-bare-keyword EXPECT_ERROR PASS "missing value for: OPTIONS")
nd_add_case(
  options-forbidden-in-sysroot EXPECT_ERROR PASS "is not allowed in MODE"
)
nd_add_case(
  options-forbidden-in-bin-url EXPECT_ERROR PASS "is not allowed in MODE"
)
nd_add_case(
  options-forbidden-in-bin-path EXPECT_ERROR PASS "is not allowed in MODE"
)
nd_add_case(
  options-forbidden-in-adapter EXPECT_ERROR PASS "is not allowed in MODE"
)
nd_add_case(mode-missing EXPECT_ERROR PASS "MODE is required")
nd_add_case(mode-invalid EXPECT_ERROR PASS "invalid MODE")
nd_add_case(
  source-url-rejects-git-tag EXPECT_ERROR PASS "is not allowed in MODE"
)
nd_add_case(
  bin-url-rejects-bin-path EXPECT_ERROR PASS "BIN_PATH is not allowed in"
)
nd_add_case(bin-path-missing-path EXPECT_ERROR PASS "BIN_PATH is required")
nd_add_case(
  bin-path-rejects-relative-path EXPECT_ERROR PASS "must be an absolute path"
)
nd_add_case(
  bin-path-rejects-missing-dir EXPECT_ERROR PASS
  "does not name an existing directory"
)
nd_add_case(unknown-keyword EXPECT_ERROR PASS "unknown arguments")
