# Several dependency modules may declare the same dependency. The override is fetched by the
# default declaration now, so a second declaration must not fetch it again.
#
# cmake_adapter is used on purpose: it is the mode where a second fetch is visible. A
# source_url dependency would hide the bug, because FetchContent_MakeAvailable() returns
# early once the content is populated.
declare_override_native_dependency(
  NdAdapterDep
  MODE cmake_adapter
  SCRIPT "${ND_FIXTURES_DIR}/overrides/count-adapter.cmake"
)

declare_default_native_dependency(NdAdapterDep MODE sysroot)
declare_default_native_dependency(NdAdapterDep MODE sysroot)

get_property(_runs GLOBAL PROPERTY ND_ADAPTER_RUNS)
if(NOT _runs EQUAL 1)
  message(FATAL_ERROR "TWICE: the adapter ran ${_runs} times, expected 1")
endif()
message(STATUS "TWICE: FETCHED ONCE")
