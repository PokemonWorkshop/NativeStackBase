# Dependency Override
`NativeStackBase` allows overriding dependencies in your CMake project. This can be useful for development or
if you have specific needs for your project.

There are two ways to override dependencies:
- Using `declare_override_native_dependency` to declare an override for a specific dependency.
- Using the `ND_OVERRIDE_FILE` environment variable to specify a file containing dependency overrides.

## Using `ND_OVERRIDE_FILE`
When configure CMake, you can pass this flag to point at a JSON file containing dependency overrides.

Like this:
```bash
cmake -DND_OVERRIDE_FILE=/path/to/override.json ..
```

The JSON file should have the following structure:

```json
{
  "dependency_name": {
    "MODE": "source_url",
    "SOURCE_URL": "http://example.com/my_dependency.tar.gz",
    "SOURCE_HASH": "SHA256=123456789",
    "OPTIONS": {
        "BIDULE": "ON"
    }
  },
  "another_dependency": {
    "MODE": "cmake_adapter",
    "SCRIPT": "/path/to/adapter.cmake"
  }
}
```

The `MODE` field and the corresponding arguments to use are exactly the same as when declaring
dependencies using `declare_override_native_dependency`.

See [docs/declaring_dependencies.md](./declaring_dependencies.md) for more details.

## Using `declare_override_native_dependency`
In your CMake code, before importing any dependencies, you can declare an override for a specific
dependency using `declare_override_native_dependency`.

```cmake
declare_override_native_dependency(
    NAME my_dependency
    MODE source_url
    SOURCE_URL "http://example.com/my_dependency.tar.gz"
    SOURCE_HASH "SHA256=123456789"
    OPTIONS
        BIDULE "ON"
)
```

The `MODE` field and the corresponding arguments to use are exactly the same as when declaring
dependencies using `declare_override_native_dependency`.

See [docs/declaring_dependencies.md](./declaring_dependencies.md) for more details.