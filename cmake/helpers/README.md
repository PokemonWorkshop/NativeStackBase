# The helpers

## Dependency management
Provided by calling `include(DeclareNativeDependency)` and `include(ImportDependency)` in your CMake project.

- `declare_default_native_dependency`: Declares the default provider for a native dependency. Can be overriden.
- `declare_override_native_dependency`: Declares an override for a native dependency. Must be called before `declare_default_native_dependency` for
the same dependency. Takes precedence over `ND_OVERRIDE_FILE`.
- `import_base_dependency`: Imports a base dependency provided by NativeStackBase. It will look into `NativeStackBase`'s `external/base` folder for the dependency configuration.
- `import_dependency`: Imports a locally configured dependency. It will look into the local `external` folder for the dependency configuration.

See [./cmake/helpers/DeclareNativeDependency.cmake](./cmake/helpers/DeclareNativeDependency.cmake) and [./cmake/helpers/ImportDependency.cmake](./cmake/helpers/ImportDependency.cmake).