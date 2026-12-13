include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# libyaml
#
# Targets exposed by this dependency:
#   yaml
#
# yaml is nasty and uses no namespace for its targets.
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package, through cmake/modules/win32/Findyaml.cmake. The
  # package ships a pkg-config file and no CMake config.
  declare_default_native_dependency(yaml MODE sysroot)
elseif(LINUX)
  # Build from source in-tree
  #
  # The URL is the git tag archive and not the pyyaml.org tarball which lacks
  # yamlConfig.cmake.in, which CMakeLists.txt requires. Same sources as the tarball.
  declare_default_native_dependency(
    yaml
    MODE source_url
    SOURCE_URL https://github.com/yaml/libyaml/archive/refs/tags/0.2.5.tar.gz
    SOURCE_HASH
      "SHA256=fa240dbf262be053f3898006d502d514936c818e422afdcf33921c63bed9bf2e"
    OPTIONS
      BUILD_TESTING=OFF
      CMAKE_POLICY_VERSION_MINIMUM=3.5
      INSTALL_CMAKE_DIR=lib/cmake/yaml
      # A static libyaml ends up in shared objects, such as Ruby's psych.so
      CMAKE_POSITION_INDEPENDENT_CODE=ON
  )
elseif(SWITCH)
  # The devkitPro portlibs ship no libyaml, and nothing on the Switch uses it yet
  message(FATAL_ERROR "libyaml is not provided on the Switch yet")
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()

# libyaml's own config package sets yaml_LIBRARIES, which a redirected package
# does not
nd_redirect_find_package_legacy(yaml TARGETS yaml PREFIX yaml)
