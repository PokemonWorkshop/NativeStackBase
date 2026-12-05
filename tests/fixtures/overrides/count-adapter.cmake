# Counts how many times it has been included. cmake_adapter is the mode where provisioning
# twice is actually observable: FetchContent_MakeAvailable() is idempotent, so a source_url
# dependency fetched twice looks exactly like one fetched once.
get_property(_nd_runs GLOBAL PROPERTY ND_ADAPTER_RUNS)
if(NOT _nd_runs)
  set(_nd_runs 0)
endif()
math(EXPR _nd_runs "${_nd_runs} + 1")
set_property(GLOBAL PROPERTY ND_ADAPTER_RUNS ${_nd_runs})
message(STATUS "TWICE: adapter run number ${_nd_runs}")
