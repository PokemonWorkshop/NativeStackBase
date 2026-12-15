# CMake guidelines
First things first: <u>yes, CMake is an awful langage</u>. But it has become the standard in the C/C++ world and has evolved significantly over the years. This page documents the modern CMake guidelines to adopt in the project.

## Formating
CMake formating should be done automatically by the use of `cmake-format`. You can install it with `pipx`
```bash
pipx install cmakelang
```

This project provide a [`.cmake-format.py` configuration file](../.cmake-format.py) which you should replicate on your repos.

You can format with:
```bash
cmake-format -i -c .cmake-format.py
```

Or alternatively use the [VSCode extension](https://marketplace.visualstudio.com/items?itemName=cheshirekow.cmake-format)

When updating an CMake helper, make sure to update its entry in `.cmake-format.py`.

## Minimum version
The minimal required version for `NativeStackBase` and its dependees should be CMake 3.28
```cmake
cmake_minimum_required(VERSION 3.28)
```

## Project Scope
A CMake `project` should be considered independent and movable to another folder without breaking anything. It should not rely on relative upper directories. In most cases you should likely have a single `project` per repository. Indicate language in the project (eg: `project(MY_PROJECT CXX C)`).

### Project language
The project should specify the langage used, and also enforce the standard requirements and portability.
```cmake
project(MyProject CXX)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
```

## Project configuration options
When possible, configuration variables should be declared using `option(MY_PROJECT_MY_OPTION "My option" ON)`. If not applicable (not ON/OFF), use regular variables. CACHE should be a
 documented exception.
All options must be declared on the top `CMakeLists.txt` of a project, preferrably just after `project(MY_PROJECT)`

## CMake variables
Regular variables should be prefered over ENV and CACHE variables.

 - ENV variable should be used for global variables
 - CACHE variables should only be used if required or if value persistance through cache
 is desired. CACHE usage should be documented
 - Internal variables should be prefixed by `_` (eg: `set(_my_internal_stuff "value")`)

## File scope
Divide and conquer, a single `CMakeLists.txt` should not define everything.
```
├── src
│   ├── my_lib.cpp
│   └── CMakeLists.txt  # Define the target my_lib and its properties
├── CMakeLists.txt      # Define the project, its configuration options and the dependencies
└── tests
    ├── cases
    └── CMakeLists.txt  # Define the tests
```

## Properties scope
Properties should have a target scope. <u>**DO NOT USE**</u> file-scope or global-scope functions/variables such as:
 - `include_directories`
 - `link_directories`
 - `link_libraries`
 - `CMAKE_CXX_STANDARD`
 - ...

Always prefer the target based version.
 - `target_include_directories`
 - `target_link_directories`
 - `target_link_libraries`
 - `target_compile_features`
 - ...

Always set `PUBLIC`/`PRIVATE`/`INTERFACE` explicitely.

## Properties transitivity
If A require B and B require C, A shouldn't have to require C explicitely.

In other words, properties transitivity must be achieved by the use of `PUBLIC`/`PRIVATE`/`INTERFACE` and target linking.

## Standard specification
A C/C++ target should specify its C/C++ standard by the use of `target_compile_features`:
```cmake
# maybe PUBLIC depending on your headers
target_compile_features(myTarget PRIVATE cxx_std_17)
```

This makes it portable and upgradable by dependees if needed.

## Paths
When refering to paths, use relatives paths prefixed with the corresponding CMake variable
 - `CMAKE_CURRENT_SOURCE_DIR` / `CMAKE_CURRENT_LIST_DIR`: the current working directory
 - `CMAKE_CURRENT_BINARY_DIR`: the build directory corresponding to the current source directory. **Don't generate file in the source-tree, only in the build-tree**
 - `PROJECT_SOURCE_DIR`: The top directory of the current project
 - `CMAKE_SOURCE_DIR`: The top directory of the whole source tree (ie: above or equal to `PROJECT_SOURCE_DIR`)
 - ...

## Organizing
For readability, try to separate sections with banners
```cmake
# ##############################################################################
# my wonderfull section
# ##############################################################################
do_stuff()
```

## Function vs Macros
Prefer `function` over `macro`. Use `macro` only when you need to manipulate the caller's scope or arguments directly.

## Argument parsing
When a function require several or complex arguments, use `cmake_parse_arguments`, with `ARG_UNPARSED_ARGUMENTS` as an error

## Log levels
```cmake
message(STATUS "A regular log")
message(AUTHOR_WARNING "Impactful condition, probably important")
message(WARNING "Possible issue for the user")
message(FATAL_ERROR "Broken contract")
```

Use `CHECK_START` / `CHECK_PASS` / `CHECK_FAIL` for progress.
