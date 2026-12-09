# CMake Adapters

An adapter is a CMake script standing in for a base dependency that does not support CMake out of the box. It
lives beside the declaration that names it, in `external/base/<name>/adapter.cmake`. This include:
- Projects using `autotools`/`Make`: they should be adapted through the use of ExternalProject
- Projects using `CMake` but in an incompatible/broken way:
  - Not supporting `FetchContent` / breaking in-tree build
  - Having incorrect or missing target definitions

> [!IMPORTANT]
> If the dependency you're trying to integrate is under the control of the project maintainers, it is recommended to
> fix the CMake support upstream rather than relying on an adapter.

## Patching
In both cases, the adapter might be required to patch the source code of the dependency. This is done using the
`nd_patch_series_command` helper defined in `cmake/helpers/PatchSeries.cmake`.

For a given adapter, the patches should be contained in a `patches` directory within the adapter's directory, with
a `series` file listing the patches in the order they should be applied.

### Usage
In your adapter, first call `nd_patch_series_command` to generate the patch command. This will parse the series at
configure time to look for missing patches.
```cmake
nd_patch_series_command("${CMAKE_CURRENT_LIST_DIR}/patches" _my_patch_command)
```

Then, in either `FetchContent` or `ExternalProject`, you can use the generated patch command to apply the patches to
the dependency's source code.
`FetchContent`
```cmake
FetchContent_Declare(
  my_dependency
  URL https://my_dependency_url.tar.gz
  URL_HASH SHA256=123456789
  PATCH_COMMAND ${_my_patch_command}
)
```

`ExternalProject`
```cmake
ExternalProject_Add(
  my_dependency
  URL https://my_dependency_url.tar.gz
  URL_HASH SHA256=123456789
  PATCH_COMMAND ${_my_patch_command}
)
```

### Strictness patches
Patches are applied in the order they are listed, with a strip level of `p1` and a fuzz level of `--fuzz=0` to ensure strict application.

If a single patch fails to apply, the build will stop immediately, ensuring that all patches are correctly applied and no partial patching occurs.

> [!NOTE]
> If required, for development purposes, we could add a strictness relaxation option to allow fuzzier patch application.

## Redirecting `find_package`
For your adapter, you might need to redirect `find_package` and its variable. This framework provides two helpers
 - `nd_redirect_find_package`: Force the redirection of `find_package` for a given dependency, making sure it always
 resolve. However it does not define actually anything. If a dependency is provided by `declare_default_native_dependency`,
 the redirection is already taken care of.
 - `nd_redirect_find_package_legacy`: Make sure a `find_package` redirection also populates the legacy `<DEP>_LIBRARY` and
 `<DEP>_INCLUDE_DIRS` variables, which some old projects still rely on. If a dependency is provided by `declare_default_native_dependency`,
 then the call to `nd_redirect_find_package_legacy` should be done in its dependency module and not in the consuming adapter.

## Adapters contract
An adapter's job is to expose the necessarry CMake targets, make sure to always check the exact required name of targets as expected by the consuming project.