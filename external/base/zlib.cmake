include_guard(GLOBAL)
include(DeclareNativeDependency)

# ##############################################################################
# zlib
#
# Targets exposed by this dependency:
#   ZLIB::ZLIB
#
# The name is the one CMake's own FindZLIB defines, and the one its modules
# link (FindPNG, FindOpenSSL). In-tree, zlib only defines it for its shared
# library, so the static one is aliased below.
# ##############################################################################

if(ANDROID)
  message(FATAL_ERROR "TODO")
elseif(WIN32)
  # Use provided MSYS2 package
  declare_default_native_dependency(zlib MODE sysroot)
elseif(LINUX)
  # Build from source in-tree
  #
  # zlib builds a shared and a static library by default, and only the shared
  # one is ZLIB::ZLIB. Build the one the tree asks for through
  # BUILD_SHARED_LIBS (not declared here, only read), so that ZLIB::ZLIB is it.
  if(BUILD_SHARED_LIBS)
    set(_nd_zlib_shared ON)
    set(_nd_zlib_static OFF)
  else()
    set(_nd_zlib_shared OFF)
    set(_nd_zlib_static ON)
  endif()
  declare_default_native_dependency(
    zlib
    MODE source_url
    SOURCE_URL
      https://github.com/madler/zlib/releases/download/v1.3.2/zlib-1.3.2.tar.xz
    SOURCE_HASH
      "SHA256=d7a0654783a4da529d1bb793b7ad9c3318020af77667bcae35f95d0e42a792f3"
    OPTIONS ZLIB_BUILD_TESTING=OFF
            ZLIB_BUILD_SHARED=${_nd_zlib_shared}
            ZLIB_BUILD_STATIC=${_nd_zlib_static}
            # A static zlib ends up in shared objects, such as Ruby's zlib.so
            CMAKE_POSITION_INDEPENDENT_CODE=ON
  )
  unset(_nd_zlib_shared)
  unset(_nd_zlib_static)
elseif(SWITCH)
  # Use portlib, through cmake/modules/switch/FindZLIB.cmake
  declare_default_native_dependency(zlib MODE sysroot)
elseif(APPLE)
  message(FATAL_ERROR "TODO")
endif()

# zlib only defines ZLIB::ZLIB for its shared library, and ZLIB::ZLIBSTATIC for
# the other. A static tree builds only the latter.
#
# Defined here and not in the branch to cover override calls as well
if(NOT TARGET ZLIB::ZLIB AND TARGET zlibstatic)
  add_library(ZLIB::ZLIB ALIAS zlibstatic)
endif()

# find_package(ZLIB) callers (libpng, freetype...) read the legacy result
# variables, which a redirected package does not set on its own
nd_redirect_find_package_legacy(zlib TARGETS ZLIB::ZLIB)
