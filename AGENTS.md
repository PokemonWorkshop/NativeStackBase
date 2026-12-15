# NativeStackBase — notes for agents
Starts by reading:
1. README.md
2. docs/cmake_style_guide.md

In case of a conflicts between this file and the documentation, always trust the documentation.

## General behavior
- Always favor refactoring of similar existing code / API / algorithm before starting to write new code. It of course only applies if something is already existing.
- In plan and agent modes, do not hesitate to ask questions if you need more information, in particular for huge complex tasks.
- For the architecture / high complexity code related tasks, behave like a Senior Software engineer / an architect.
- Challenge the solutions I am proposing (if there is an existing better way, don't challenge everything for the sake of challenge...).
- Format with `cmake-format` using `.cmake-format.py`.

## 1. Working on this repo

- **Discuss before implementing.** Propose the approach first, especially for
  anything touching the public API or the design. Do not land code off the back
  of a question.
- **Never commit or push** unless asked. The owner reviews first.
- **Verify, do not recall.** CMake behaviour must be checked against the real
  docs (`cmake --help-command|--help-property|--help-module`)
  or against generated build trees already on disk. Several "obvious" CMake
  behaviours in this area are the opposite of what they look like.
- **Do not document how CMake works.** The docs in this repo say *what to call*
  in this stack. Explaining CMake internals is out of scope.
- **Keep prose short.** Short
  sentences, tables and code blocks over paragraphs. No walls of text.
- **Changing a public command** means updating: its header comment, the
  `additional_commands` block in `.cmake-format.py`, the relevant `README.md`,
  and the test suite.

## 2. CMake conventions

Read `cmake/helpers/DeclareNativeDependency.cmake` as the reference for style.

- `include_guard(GLOBAL)` at the top of **every** helper file. In
  `DeclareNativeDependency.cmake` this is load-bearing, not hygiene: redefining
  a command makes CMake rebind the previous definition to the same name with an
  `_` prefix, so a second include would rebind `_nd_get_dependency_mode` to its
  own public wrapper and recurse to depth 1000.
- **Naming.** Public: `declare_*`, `nd_*`. Internal: `_nd_*`, and
  `_declare_nd_<mode>` for a mode implementation.
- **Header comment per public command**: one-line purpose, prose, `Usage:` with
  every mode spelled out, then `Named parameters:`. Section banners are
  `# #####...`.
- **`string(APPEND)`, never `list(APPEND)`,** when building a list whose values
  may themselves be lists — `list(APPEND)` destroys the `\;` escaping. See
  `OverrideFile.cmake`.
- **always prefer target-based functions** (`target_link_libraries`, `set_target_properties`,
  etc.) over global functions (`add_library`, `add_executable`), or even worse, global
  variables like `CMAKE_C_FLAGS` or `CMAKE_EXE_LINKER_FLAGS`.
- **for if-conditions over targeted systems, be explicit, no `else()` branch**: always check for the
  specific platform (`ANDROID`, `WIN32`, `LINUX`, `SWITCH`, `APPLE`) and avoid a
  catch-all `else()` that could hide unsupported platforms.

### Gotchas already paid for

| trap | what happens |
| --- | --- |
| re-including a file that redefines a command | old definition rebinds to `_`-prefixed name → infinite recursion |
| `PARSE_ARGV` inside a `macro()` | parses the *enclosing function's* arguments |
| `foreach(x IN LISTS ENV{VAR})` | iterates nothing; copy to a normal variable first |
| `file(TO_CMAKE_PATH)` on a Windows path | eats the drive-letter colon (`C:/…` → `C;/…`) |
| a relative `-D<var>=<path>` of type `PATH` | absolutised against the current working directory |
| `FETCHCONTENT_SOURCE_DIR_<dep>` | skips the patch step entirely — a patch "verified" that way is not verified |

## 3. Framework design decisions

- **Declaring is not provisioning.** `declare_default_native_dependency()` only
  records; provisioning happens later.
  `declare_override_native_dependency()` records too, and **never fetches** —
  the JSON path and the CMake path behave identically, so there is one behaviour
  to understand.
- **Records live in ENV variables** (`_ND_<dep>_*`), because declarations happen
  across directory scopes and inside FetchContent subprojects, which CMake
  variables do not cross. They last for the CMake process, which is why every
  test case is its own `cmake` invocation.
- **All modes must expose the same target names.** A consumer cannot see how a
  dependency was provided and must not have to care. This is the invariant the
  whole design rests on; aliases in `external/base/*.cmake` exist to hold it.
- **Imported targets are created `GLOBAL`.** `find_package` otherwise scopes
  them to the calling directory, so a dependency declared in one sub-repo would
  be invisible to its siblings and could not be aliased — and the modes would
  stop being interchangeable.
- **`find_package` is redirected** through `CMAKE_FIND_PACKAGE_REDIRECTS_DIR`,
  because external projects in the tree call `find_package` with a spelling we
  do not control. Only a config file there outranks a find module, and only the
  lowercase-hyphen file name matches every capitalisation.
- **`sysroot` is deliberately *not* redirected.** Its contract is to use what
  the system provides, including the find modules in `cmake/modules/`. A
  redirect would shadow them and silently drop the legacy variables they set.
- **Legacy `<PREFIX>_LIBRARIES` variables are opt-in and stated**, via
  `nd_redirect_find_package_legacy(... TARGETS ...)`. Link order cannot be
  derived from a target property, so it is written down.
- **No `COMPONENTS`.** A redirected package cannot satisfy them; the call
  hard-errors.
- **Overrides**: must be declared *before* the default they replace; replace the
  whole declaration including `OPTIONS`; a conflicting duplicate is an error; an
  unconsumed override is a warning.
- **A JSON override file** (`-DND_OVERRIDE_FILE=/path.json`) exists because most
  developers on these projects are not CMake users and should not have to edit
  CMake to make an experimental build. It is loaded in NativeStackBase before
  any `external/base/**` file, and registered in `CMAKE_CONFIGURE_DEPENDS`.

## 4. Using the framework

- **One file per dependency** in `external/base/`, with every platform branch
  present — including unimplemented ones, so an unsupported platform fails where
  the decision belongs. See `external/base/README.md`.
- **`source_url` declarations are pinned** to what PokemonSDKBinaries ships:
  version, URL and `SHA256` from `config/<platform>-sources.lock`, `OPTIONS`
  from the build script. A developer build and a release build must compile the
  same code.
- **`BUILD_SHARED_LIBS` is never declared by a dependency.** Shared versus
  static is a decision for the whole tree.
- **Adapters are a last resort.** If the dependency is ours, fix it upstream.
  Adapters exist for projects that cannot be consumed directly — broken
  in-tree builds, missing targets, autotools. See `external/base/ADAPTERS.md`.
- **Patches** live in an adapter's `patches/` with a `series` file, are applied
  `-p1` with `--fuzz=0`, and fail the build immediately. A patch that applies
  partially is worse than one that fails.
- **Install setup for a library** is documented in `docs/library_design.md` —
  include-directory split, namespaced alias, install rules, config package.
  Every repo calls `nd_make_install_rpath_relocatable()` before its first
  target.

## 5. Tests

`tests/` is a CTest suite; read `tests/README.md` first.

```sh
cmake -S . -B build_tests -DND_HELPER_TEST_SUITE=ON
ctest --test-dir build_tests -j8
```

- Every case is its own `cmake` configure, because the ENV records above would
  otherwise leak between cases.
- The harness is `LANGUAGES NONE`, so a case **cannot create a real library
  target**. Anything needing a compiler needs a real build outside the harness.
- `PASS` regexes must be **short**: CMake wraps the text of warnings and errors,
  and a long pattern straddles the line break and never matches. `STATUS` output
  is not wrapped, which is why fixtures report through it.
- **A green suite proves nothing until a case has been seen to fail.** After
  adding tests, break the helper deliberately and confirm the right cases go
  red.

## 6. Direction

The framework exists so that every repository in the stack declares *where a
dependency comes from* in one place, per platform, and so that a consumer never
has to know which mechanism provided it. Two consequences guide most decisions:

1. **Prefer fixing the real project over working around it.** Upstream fix,
   then fork, then adapter, then patch — in that order.
2. **Fail loudly and early.** Silent divergence between platforms or between
   modes is the failure this framework is built to prevent, so new behaviour
   should come with an error or an author warning rather than a convention
   people are expected to remember.

