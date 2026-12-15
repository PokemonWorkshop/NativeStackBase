# Ruby Extension Design
This document outlines the specificities for designing a native ruby Extension with NativeStackBase.

> [!IMPORTANT]
> Most guidelines from [docs/library_design.md](../docs/library_design.md) still apply.

## Importing ruby
Import it in your top-level CMake file:
```cmake
nd_import_base_dependency(Ruby)
```

### Choosing Ruby
- If `ND_USE_SYSTEM_RUBY` is `OFF` or not defined, NativeStackBase will build Ruby from source automatically. See [external/base/Ruby.cmake](../external/base/Ruby.cmake).
- If `ND_USE_SYSTEM_RUBY` is `ON`, NativeStackBase will use the Ruby available from the PATH instead of building it from source.

## Defining your target
When defining your target for the Ruby extension, `MODULE` should be used instead of `SHARED`:
```cmake
if(BUILD_SHARED_LIBS)
  set(_lib_type MODULE)
else()
  set(_lib_type STATIC)
endif()

add_library(
  MyExtension
  ${_lib_type}
  ${CMAKE_CURRENT_SOURCE_DIR}/my_extension.cpp
)
```

## Enforcing extension name
The filename of a Ruby extension matters, enforce it with:
```cmake
set_target_properties(
  MyExtension
  PROPERTIES OUTPUT_NAME my_extension
)
```

## Linking Ruby
The target of your C++ library should link against Ruby to access the Ruby development headers and libraries.
```cmake
target_link_libraries(MyExtension PUBLIC Ruby::ruby)
```

## Ruby shenanigans
`NativeStackBase` provide a helper to set the following:
 - file extension
 - linking flags
 - removing `lib` prefix for the output filename

```cmake
include(RubyExtension)
nd_mark_as_ruby_extension(MyExtension)
```