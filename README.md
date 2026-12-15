🚧 *This repository is still in its early stages and might evolve significantly over time* 🚧

# NativeStackBase

`NativeStackBase` is the base repository for managing the native stack of PSDK. It is built using modern CMake with
the goal of providing a consistent and reliable foundation for building and managing native dependencies across different platforms.

It consists of two main parts:
 1. The ***Framework***: a set of CMake helpers to unify and simplify the management of native
 dependencies across different platforms.
 2. The ***Base Dependencies***: the collection of every native dependency, <ins>version pinned</ins>, *external* to PokemonWorkshop, providing a
 standardized way to include and manage them within the project.

## Overview
### Importing the framework
To use the NativeStackBase framework and import dependencies, you first include this repository in your top CMake file:
```cmake
# ##############################################################################
# NativeStackBase helpers and tools
# ##############################################################################
include(FetchContent)
FetchContent_Declare(
  NativeStackBase
  GIT_REPOSITORY https://github.com/PokemonWorkshop/NativeStackBase.git
  GIT_SHALLOW ON
  GIT_TAG wip/poc
)
FetchContent_MakeAvailable(NativeStackBase)
```

And then you setup the base helpers
```cmake
list(APPEND CMAKE_MODULE_PATH ${nativestackbase_SOURCE_DIR}/cmake/helpers)

include(InstallRuntime)
nd_make_install_rpath_relocatable()
```

To learn more about all the helpers and their usage, see the [cmake/helpers/README.md](./cmake/helpers/README.md).

### Using the framework
Once this is done, you can use the provided helpers to declare and import native dependencies.


You can import dependencies:
```cmake
nd_import_dependency(LiteCGSS)    # Locally configured dependency
nd_import_base_dependency(Ruby)   # Base dependency - provided by NativeStackBase
```

Which provides you targets to link against:
```cmake
target_link_libraries(LiteRGSS PRIVATE LiteCGSS::LiteCGSS_engine Ruby::ruby)
```

To learn more about how to design a library/project with NativeStackBase, see:
 - How-to declare & import your own dependencies: [docs/declaring_dependencies.md](./docs/declaring_dependencies.md)
 - How to design you project to properly integrate with `NativeStackBase`: [docs/library_design.md](./docs/library_design.md)

### Base Dependencies
Base dependencies are listed in the `external/base` folder. One file per dependency.

In each base dependency file, for each target system (e.g., Windows, Linux, macOS), there is a corresponding configuration specifying how we get the dependency. There are six different ways to provide a dependency:
1. `sysroot`: Prebuilt dependency available on the system or in the toolchain sysroot. (MSYS2, apt, portlibs...)
2. `git`: A git repository, built from source as part of the build process.
3. `source_url`: A tarball or archive available at a URL, built from source as part of the build process.
4. `bin_url`: A prebuilt binary available at an URL.
5. `bin_path`: A prebuilt binary available at a local path.
6. `cmake_adapter`: A custom CMake adapter script: for dependencies not compatible with CMake or require special
 handling during the build process.

The configuration in `external/base/<dependency>.cmake` is to be considered the **<ins>authoritative source</ins>** for how the dependency should be obtained and built for each target system.

To learn more about how to add a new base dependency, see the [external/base/README.md](external/base/README.md).

### Overriding a dependency
When working with any project, you might need to sometimes override how a specific dependency is provided (a base one or a PokemonWorkshop one).

Dependencies are global in the framework, meaning that when you override a dependency, it affects all projects using that dependency within the same build context.

The easiest way for a non-CMake develop to override a dependency is to use a JSON override file:
```json
{
    "SFML": {
        "MODE": "git",
        "GIT_REPOSITORY": "https://github.com/Batman/my_wonderful_SFML_fork.git",
        "GIT_TAG": "feature/im_batman"
    }
}
```
```bash
cmake -DND_OVERRIDE_FILE=/absolute/path/to/override.json ..
```

To learn more about overriding dependencies, see the [docs/dependency_override.md](./docs/dependency_override.md).


### CMake guidelines
Every layer on the NativeStack should use `NativeStackBase` and be wrapped into `NativeStackBuilder`.

Before attempting any modification of the CMake code, make sure to read the [docs/cmake_style_guide.md](./docs/cmake_style_guide.md)

## Testing
### Helper testing
The CMake helpers of this repo come with a test suite.
```bash
cmake -B build_tests -DND_HELPER_TEST_SUITE=ON
ctest --test-dir build_tests --output-on-failure
```

### Base dependency testing
To ensure the base dependencies builds correctly:
```bash
cmake -B build_base_deps -DND_BUILD_BASE_DEPENDENCIES=ON
cmake --build build_base_deps --target all -j$(nproc)
```

> [!IMPORTANT]
> This will only build on your current platform and will not cross-compile for other platforms.

## Documentation
 - Documentation under `docs/` folder is for this repository and consumers of this repository
 - Documentation for this repository only should be in a `README.md` file in the corresponding folders
   - `cmake/helpers/README.md`
   - `external/base/README.md`
   - ...