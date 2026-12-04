# TARGETS is a list because static link order matters and is not derivable from any target
# property - cmake/modules/switch/FindVORBIS.cmake:66-69 states it by hand for exactly this
# reason. The order given must survive verbatim into _LIBRARIES.
declare_default_native_dependency(
  NdFakeBinDep
  MODE bin_path
  BIN_PATH "${ND_FIXTURES_DIR}/binpkg"
)

add_library(
  nd_first INTERFACE
)
add_library(
  nd_second INTERFACE
)
add_library(
  nd_third INTERFACE
)

nd_redirect_find_package_legacy(
  NdFakeBinDep TARGETS nd_third nd_first nd_second
)

find_package(NdFakeBinDep REQUIRED)

if(NOT NDFAKEBINDEP_LIBRARIES STREQUAL "nd_third;nd_first;nd_second")
  message(FATAL_ERROR "LEGACY: order is '${NDFAKEBINDEP_LIBRARIES}'")
endif()
message(STATUS "LEGACY: ORDER PRESERVED")
