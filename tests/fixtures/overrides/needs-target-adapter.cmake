# Stands in for an adapter that consumes another dependency's target, the way the SFML
# adapter requires Freetype::Freetype to exist before it runs.
if(NOT TARGET NdFakeBinDep::NdFakeBinDep)
  message(
    FATAL_ERROR
      "ORDER: the adapter ran before NdFakeBinDep::NdFakeBinDep existed"
  )
endif()
message(STATUS "ORDER: ADAPTER SAW THE TARGET")
