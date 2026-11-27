# Find modules
This directory contains CMake find modules for various dependencies used in the project.
These are to be used for `sysroot` dependencies in order to locate the library in either the toolchain sysroot or the host system.

When implementing a new find module, make sure to define both the legacy variables (e.g., `FOO_INCLUDE_DIR`, `FOO_LIBRARY`), and the modern CMake targets for the dependency (e.g., `foo::foo`).
