# Base dependencies

One file per dependency, named after it, declaring where that dependency comes
from on each platform. A consumer imports the file and then links the targets it
names:

```cmake
nd_import_base_dependency(vorbis)
target_link_libraries(my_target PRIVATE Vorbis::vorbis)
```

The name is the file name, and it is case-sensitive: `SFML`, not `sfml`.

## The shape of a file

```cmake
include_guard(GLOBAL)
include(DeclareNativeDependency)

# ############################################################################
# <Name>
#
# Targets exposed by this dependency:
#   <Ns>::<name>
# ############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package
  declare_default_native_dependency(<name> MODE sysroot)
elseif(LINUX)
  # Build from source in-tree
  declare_default_native_dependency(<name> MODE source_url ...)
elseif(SWITCH)
  # Use portlib
  declare_default_native_dependency(<name> MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()
```

Every branch is present, even unimplemented ones, so that an unsupported
platform fails where the decision belongs instead of somewhere further down.

The banner's target list is the contract. **All modes must expose the same
target names**, because a consumer cannot see how a dependency was provided and
must not have to care.

## Pinning

A `source_url` declaration must match what PokemonSDKBinaries ships. Take the
version, URL and `SHA256` from `config/<platform>-sources.lock` and the OPTIONS
from the build script, so that a developer build and a release build compile
the same code. Note `linux/x86_64/build-dependencies.sh` applies
`BUILD_TESTING=OFF` to every dependency through its own helper, so a
declaration has to pass it explicitly.

`BUILD_SHARED_LIBS` is never declared here. It is a decision for the whole
tree.

## Aliases, only when the names differ

Some projects expose a different target name in-tree than in their installed
package. Where that happens, add the alias **after** the `endif()`, so an
override is covered too:

```cmake
if(NOT TARGET Vorbis::vorbis)
  add_library(Vorbis::vorbis ALIAS vorbis)
endif()
```

Do not add this blindly. Most projects already declare their own namespaced
alias in-tree, which makes the block dead code — libogg, FLAC and openal-soft
all do. Check the dependency's own `CMakeLists.txt` first, and say in the
banner where the alias comes from when it is theirs.

## Legacy find_package variables

A dependency that is only consumed through targets needs nothing more. One that
is consumed by a project reading `<PREFIX>_LIBRARIES` / `<PREFIX>_INCLUDE_DIRS`
variables, as SFML 2.6 does, needs them published:

```cmake
nd_redirect_find_package_legacy(
  vorbis TARGETS Vorbis::vorbisenc Vorbis::vorbisfile Vorbis::vorbis Ogg::ogg
)
```

Three rules:

- `TARGETS` is **in link order**, dependents before dependencies, because these
  may be linked statically. It cannot be derived from a target property, so it
  is stated.
- Only the documented *result* names are published. A consumer that reads a
  find module's internal names instead — `<PREFIX>_LIBRARY`,
  `<PREFIX>_INCLUDE_DIR` — is showing its own quirk, so bind those in that
  consumer's adapter, not here.
- It is a no-op under `MODE sysroot`, where the find module sets them itself.

## Depending on another base dependency

Include it first, inside the branch that needs it. libvorbis and FLAC both call
`find_package(Ogg)` from their own CMakeLists, which the ogg declaration's
redirect then answers:

```cmake
elseif(LINUX)
  nd_import_base_dependency(ogg)
  declare_default_native_dependency(vorbis MODE source_url ...)
```

The order matters: the import has to come before the declaration that needs it.

## Adapters and patches

A dependency that needs an adapter or a patch series keeps them in a directory
of its own name beside the declaration - `SFML.cmake` next to `SFML/`. The
declaration is what names the adapter, relative to itself, so the path never
reaches the project importing it:

```cmake
declare_default_native_dependency(
  SFML MODE cmake_adapter SCRIPT ${CMAKE_CURRENT_LIST_DIR}/SFML/adapter.cmake
)
```

See [ADAPTERS.md](ADAPTERS.md) for what an adapter owes its consumers.
