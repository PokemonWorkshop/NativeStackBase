# Dependency Design
This document outlines the guidelines on how to declare a dependency using `NativeStackBase`.

First, make sure you've read the [docs/cmake_style_guide.md](./cmake_style_guide.md)

## Base vs NativeStack dependencies
Two cases:
 1. The dependency is a base dependency: not part of the NativeStack ecosystem. It belongs in `NativeStackBase` repository under `external/base/<name>.cmake`, and it should be unique.
 2. The dependency is a NativeStack dependency: part of the NativeStack ecosystem. It belongs in your repository under `external/<name>.cmake`.

## Dependency file
One file per dependency, named after it, it declares where that dependency comes from, on each platform,
and optionnally how it is configured.

### The shape of a file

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

### Dependency MODE
`NativeStackBase` supports different way of providing a dependency, specified by the `MODE` argument in `declare_default_native_dependency`.

#### `sysroot`
Indicates the dependency is provided pre-compiled, by the system, a pre-installed environment or a toolchain sysroot.

#### `source_url`
Indicates the dependency is built from source, downloaded from a specified URL.

It takes the following arguments:
 - `SOURCE_URL`: The URL from which to download the source code of the dependency.
 - `SOURCE_HASH`: The hash of the source code archive, format: `<algorithm>:<hash>`, e.g., `SHA256:abcdef123456...`

#### `git_url`
Indicates the dependency is built from source, cloned from a specified Git repository.

It takes the following arguments:
 - `GIT_URL`: The URL of the Git repository containing the source code of the dependency.
 - `GIT_TAG`: The tag, branch, or commit to checkout.

#### `bin_url`
Indicates the dependency is provided as a pre-compiled binary, downloaded from a specified URL.

It takes the following arguments:
 - `BIN_URL`: The URL from which to download the binary of the dependency.
 - `BIN_HASH`: The hash of the binary archive, format: `<algorithm>:<hash>`, e.g., `SHA256:abcdef123456...`

> [!IMPORTANT]
> This mode requires the precompiled blob to comes with a CMake config file that can be found by `find_package`.

#### `bin_path`
Indicates the dependency is provided as a pre-compiled binary, located at a specified path on your filesystem.

It takes the following arguments:
 - `BIN_PATH`: The path to the binary of the dependency.
 - `BIN_HASH`: The hash of the binary archive, format: `<algorithm>:<hash>`, e.g., `SHA256:abcdef123456...`

> [!IMPORTANT]
> This mode requires the precompiled blob to comes with a CMake config file that can be found by `find_package`.

#### `cmake_adapter`
This mode is reserved for dependencies that does not support CMake natively or requires significant adaptation to be used with CMake in-tree build.

It takes the following arguments:
 - `SCRIPT`: An absolute path to a CMake script.

The script should be kept in a directory of its own name beside the declaration - `SFML.cmake` next to `SFML/adapter.cmake`

See [docs/cmake_adapters.cmake](./cmake_adapters.cmake) for what an adapter owes its consumers.

## Version pinning
When a dependency is used in production, the version should be pinned. This especially matters with git provided dependencies, that should likely pin a commit, as tags or branches may move over time.

> [!IMPORTANT]
> If two projects declare the same dependency, with conflicting modes, versions or configurations, the build system will detect it and throw an error.

## Depending on another dependency

Include it first, inside the branch that needs it.

```cmake
elseif(LINUX)
  nd_import_base_dependency(ogg)
  declare_default_native_dependency(vorbis MODE source_url ...)
```

The order matters: the import has to come before the declaration that needs it.

## Aliases, only when the names differ - (Base dependency only)
Some projects expose a different target name in-tree than in their installed
package. Where that happens, add the alias **after** the `endif()`, so an
override is covered too:

```cmake
if(NOT TARGET Vorbis::vorbis)
  add_library(Vorbis::vorbis ALIAS vorbis)
endif()
```

## Legacy find_package variables - (Base dependency only)

A dependency that is only consumed through targets needs nothing more. One that
is consumed by an old project reading legacy `<PREFIX>_LIBRARIES` / `<PREFIX>_INCLUDE_DIRS`
variables, needs them published:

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

