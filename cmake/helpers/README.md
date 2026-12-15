# The helpers

## Dependency management
Provided by calling `include(DeclareNativeDependency)` and `include(ImportDependency)` in your CMake project.

- `declare_default_native_dependency`: Declares the default provider for a native dependency. Can be overriden.
- `declare_override_native_dependency`: Declares an override for a native dependency. Must be called before `declare_default_native_dependency` for
the same dependency. Takes precedence over `ND_OVERRIDE_FILE`.
- `import_base_dependency`: Imports a base dependency provided by NativeStackBase. It will look into `NativeStackBase`'s `external/base` folder for the dependency configuration.
- `import_dependency`: Imports a locally configured dependency. It will look into the local `external` folder for the dependency configuration.

See [./cmake/helpers/DeclareNativeDependency.cmake](./cmake/helpers/DeclareNativeDependency.cmake) and [./cmake/helpers/ImportDependency.cmake](./cmake/helpers/ImportDependency.cmake).

## Installation helpers
Provided by `include(InstallRuntime)` in your CMake project.

- `nd_make_install_rpath_relocatable`: Adjusts the RPATH of installed binaries to be relocatable. This
**MUST** be called in your top-level CMake file, before defining any targets or importing dependencies.

## Ruby helpers
Provided by `include(RubyExtension)` in your CMake project.

- `nd_mark_as_ruby_extension`: Marks a target as a Ruby extension. This ensures that the target is named
 and linked correctly as a Ruby extension.

## Patch helpers
Provided by `include(PatchSeries)` in your CMake project.

- `nd_patch_series_command`: Apply a series of patches for a CMake adapter.

## `find_package` redirection
Provided by `include(RedirectFindPackage)` in your CMake project.

- `nd_redirect_find_package`: Redirects the `find_package` call for a specific dependency to a custom location or configuration. Callled automatically by modes `bin_url` and `bin_path` when resolving dependencies. Also helpful in CMake adapters.
- `nd_redirect_find_package_legacy`: Defines the legacy CMake variables `<NAME>_LIBRARIES` / `<NAME>_INCLUDE_DIRS` for a specific dependency. This is useful for projects that rely on the older CMake variable conventions.