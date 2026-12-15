# Library Design Guidelines
This document outlines the guidelines on how to produce a C/C++ library for the NativeStack ecosystem of PokemonWorkshop. This only applies to libraries intended to be part of the NativeStack ecosystem.

First, make sure you've read the [docs/cmake_style_guide.md](./cmake_style_guide.md)

Then, if you are designing a native Ruby extension, you should also read: [docs/ruby_extension_design.md](./ruby_extension_design.md)

> [!IMPORTANT]
> To add an external (not part of PokemonWorkshop) library to the NativeStack ecosystem, you should
> instead follow the guidelines for adding a base dependency:
> [external/base/README.md](../external/base/README.md).

## The basics
### Create the target
Start by listing the source of your library and creating the target
```cmake
add_library(MyLibrary
  ${CMAKE_CURRENT_SOURCE_DIR}/my_lib.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/utils.cpp
)
```

Explicit listing is prefered over GLOB rules. Headers should not be included as a source unless exceptions.

### Configure the target
Then you should configure the properties of your target:
 - dependencies
 - include directories
 - compilation definitions
 - compiler/linker configuration

#### Linking dependencies
```cmake
target_link_libraries(
  MyLibrary
  PUBLIC foo    # dependency exposed in headers, need to be PUBLIC
  PRIVATE bar   # dependency used internally only => PRIVATE
)
```

With `foo` and `bar` being modern CMake targets, you automatically have access to their include & linking directories.

#### Include directories
Tell your code and your dependents where to find your headers
```cmake
target_include_directories(MyLibrary PUBLIC
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
  $<INSTALL_INTERFACE:include>
)
```

#### Compilation definitions
```cmake
if(MY_LIB_USES_XX)
  # PUBLIC if exposed in headers, PRIVATE otherwise
  target_compile_definitions(MyLibrary PUBLIC MY_LIB_USES_XX)
endif()
```

#### Compiler & linker configuration
```cmake
# C++ standard, PUBLIC if exposed in headers
target_compile_features(MyLibrary PUBLIC cxx_std_17)

# Custom flags
target_compile_options(
  MyLibrary
  PRIVATE -Wall -Wextra -pedantic
)
```

### Add a namespace
You should publish an alias of your library in a namespace in the build tree, so that installed targets
and build-tree targets are always the same.

```cmake
add_library(MyLibrary::MyLibrary ALIAS MyLibrary)
```

The namespaced alias is the name the dependents should use to refer to your library.

## Making the library installable
This step is required so that the library can be easily exported, and used by other projects:
- when building the entire native stack
- (optional) as a precompiled library reused in a CI

### Prepare the library
#### Relocatable RPATH
You must make sure to call `nd_make_install_rpath_relocatable()` in your top-level `CMakeLists.txt` file.

#### Include directories
You must split the `PUBLIC` include directories between `BUILD_INTERFACE` and `INSTALL_INTERFACE`:
 - `BUILD_INTERFACE` for where to find the headers in the build tree
 - `INSTALL_INTERFACE` for where to find the headers in the install tree

```cmake
target_include_directories(foo PUBLIC
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
  $<INSTALL_INTERFACE:include>
)
```

> [!IMPORTANT]
> Be careful with the path you provide to provide the same exact include API for both in-tree and installed package.
> If `#include <foo/bar.h>` works in the build tree, it should also work after installation.


### Install rules
First, declare where to install the library itself (library, binaries...)

```cmake
include(GNUInstallDirs)

install(
  TARGETS foo
  EXPORT fooTargets
  RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
  LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
  ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
)
```

Give all three destinations, even if you only build one kind today: a shared `foo` on Windows splits into `foo.dll` in
`bin/` and `foo.lib` in `lib/`.

#### Headers
```cmake
install(
  # Here you reference the source directory containing the headers
  DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/src/foo   # no trailing slash, it matters
  DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
  FILES_MATCHING PATTERN "*.h"
)
```

> [!IMPORTANT]
> The result must match the `INSTALL_INTERFACE` path declared above, so that `#include <foo/bar.h>` resolves the same way
> in both trees. `FILES_MATCHING` keeps the `.cpp` files out when sources sit next to headers, not needed when headers are in a separate directory.

### (Optional) Export a CMake package
This step is required if you want your library to be used in MODE `bin_url` / `bin_path` by other libraries.

The goal is to export a CMake config to make your library discoverable by CMake.

#### Targets
```cmake
install(
  EXPORT fooTargets
  FILE fooTargets.cmake
  NAMESPACE foo::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/foo
)
```

`NAMESPACE foo::` makes the installed target `foo::foo`, matching the build-tree alias.

Do **not** add `export(EXPORT fooTargets ...)`, the build-tree variant.

#### Config file
Create a dedicated template file for your config:
`cmake/foo-config.cmake.in`
```cmake
@PACKAGE_INIT@

include(CMakeFindDependencyMacro)
# Call `find_dependency()` for each dependency exposed in `foo`'s public interface.
find_dependency(bar)

include("${CMAKE_CURRENT_LIST_DIR}/fooTargets.cmake")
```

Then in your `CMakeLists.txt`, configure and install the package config files:
```cmake
include(CMakePackageConfigHelpers)

configure_package_config_file(
  ${PROJECT_SOURCE_DIR}/cmake/foo-config.cmake.in "${CMAKE_CURRENT_BINARY_DIR}/foo-config.cmake"
  INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/foo
)
# --- only if you `project()` is versionned ---
write_basic_package_version_file(
  "${CMAKE_CURRENT_BINARY_DIR}/foo-config-version.cmake"
  COMPATIBILITY SameMajorVersion
)
# --- ---

install(
  FILES "${CMAKE_CURRENT_BINARY_DIR}/foo-config.cmake"
        "${CMAKE_CURRENT_BINARY_DIR}/foo-config-version.cmake"
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/foo
)
```

> [!IMPORTANT]
> The casing in the config file MUST match the exact name as declared in `external/`.
> ie: if the dependency is declared as `bAr` in `external/`, the config file must be named `bar-config.cmake` or `bArConfig.cmake`.

Do not split `foo` into components, the framework's redirection rejects them.
